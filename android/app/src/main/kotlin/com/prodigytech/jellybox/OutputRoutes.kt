package com.prodigytech.jellybox

import android.content.Context
import android.media.MediaRoute2Info
import android.media.MediaRoute2ProviderService
import android.media.MediaRouter2
import android.media.RouteDiscoveryPreference
import android.media.RoutingSessionInfo
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.annotation.RequiresApi
import com.ryanheise.audioservice.VolumeControlId
import io.flutter.plugin.common.MethodChannel

data class OutputRouteSpec(val id: String, val name: String)

object OutputRoutes {
    const val FEATURE = "com.prodigytech.jellybox.feature.OUTPUT"
    const val VOLUME_MAX = 100
    private const val TAG = "OutputRoutes"

    var routes: List<OutputRouteSpec> = emptyList()
        private set
    var currentId: String? = null
        private set
    var volume: Int = 0
        private set
    var channel: MethodChannel? = null

    val spec: OutputRouteSpec?
        get() = currentId?.let { id -> routes.firstOrNull { it.id == id } }

    private var router: Any? = null
    private var controllerId: String? = null

    fun publish(context: Context, next: List<OutputRouteSpec>, current: String?, level: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        val router = routerFor(context)
        val previous = currentId
        routes = next
        currentId = current
        volume = level
        if (previous != current) {
            Log.i(TAG, "current output $previous -> $current")
            setControllerId(null)
            router.transferring = null
            router.releaseRemote()
        }
        OutputRouteService.instance?.publish()
        if (current != null) router.transferWhenListed()
    }

    fun pickedBySystem(routeId: String, sameSession: Boolean = false) {
        Log.i(TAG, "system picked $routeId")
        currentId = routeId
        if (!sameSession) setControllerId(null)
        channel?.invokeMethod("outputSelected", routeId)
    }

    fun requestScan() {
        channel?.invokeMethod("scan", null)
    }

    fun onVolumeFromSystem(level: Int) {
        if (currentId == null) return
        volume = level
        channel?.invokeMethod("setVolume", level.toDouble() / VOLUME_MAX)
    }

    private fun leftForPhone(left: OutputRouteSpec) {
        Log.i(TAG, "system moved ${left.id} back to the phone")
        currentId = null
        OutputRouteService.instance?.publish()
        setControllerId(null)
        channel?.invokeMethod("phoneSelected", left.id)
    }

    private fun setControllerId(id: String?) {
        if (controllerId == id) return
        controllerId = id
        Log.i(TAG, "volume control id $id")
        VolumeControlId.set(id)
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun routerFor(context: Context): Router {
        val existing = router as Router?
        if (existing != null) return existing
        return Router(context.applicationContext).also { router = it }
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private class Router(context: Context) {
        private val router = MediaRouter2.getInstance(context)
        private val executor = context.mainExecutor
        private val released = mutableSetOf<String>()
        var transferring: String? = null

        private val routeCallback = object : MediaRouter2.RouteCallback() {
            override fun onRoutesAdded(routes: List<MediaRoute2Info>) = transferWhenListed()
            override fun onRoutesChanged(routes: List<MediaRoute2Info>) = transferWhenListed()
            override fun onRoutesRemoved(routes: List<MediaRoute2Info>) = Unit
        }

        private val transferCallback = object : MediaRouter2.TransferCallback() {
            override fun onTransfer(
                oldController: MediaRouter2.RoutingController,
                newController: MediaRouter2.RoutingController,
            ) {
                transferring = null
                val wanted = spec
                val ours = oldController.id in released
                if (newController == router.systemController || wanted == null) {
                    if (!ours && wanted != null && isCurrent(oldController, wanted)) {
                        leftForPhone(wanted)
                    } else {
                        setControllerId(null)
                    }
                    return
                }
                if (controls(newController, wanted)) setControllerId(newController.id)
            }

            override fun onTransferFailure(requestedRoute: MediaRoute2Info) {
                transferring = null
                Log.w(TAG, "transfer to ${requestedRoute.id} failed")
            }

            override fun onStop(controller: MediaRouter2.RoutingController) {
                val wanted = spec
                if (released.remove(controller.id)) {
                    if (controller.id == controllerId) setControllerId(null)
                } else if (wanted != null && isCurrent(controller, wanted)) {
                    leftForPhone(wanted)
                } else if (controller.id == controllerId) {
                    setControllerId(null)
                }
            }
        }

        init {
            router.registerRouteCallback(
                executor,
                routeCallback,
                RouteDiscoveryPreference.Builder(listOf(FEATURE), false).build(),
            )
            router.registerTransferCallback(executor, transferCallback)
        }

        fun transferWhenListed() {
            val wanted = spec ?: return
            val remote = router.controllers.firstOrNull { it != router.systemController }
            if (remote != null && controls(remote, wanted)) {
                setControllerId(remote.id)
                return
            }
            if (transferring == wanted.id) return
            val route = router.routes.firstOrNull { matches(it, wanted) } ?: return
            transferring = wanted.id
            router.transferTo(route)
        }

        fun releaseRemote() {
            for (controller in router.controllers) {
                if (controller == router.systemController) continue
                released.add(controller.id)
                controller.release()
            }
        }

        private fun isCurrent(controller: MediaRouter2.RoutingController, wanted: OutputRouteSpec) =
            controller != router.systemController &&
                (controller.id == controllerId || controls(controller, wanted))

        private fun controls(controller: MediaRouter2.RoutingController, wanted: OutputRouteSpec) =
            controller != router.systemController && controller.selectedRoutes.any { matches(it, wanted) }

        private fun matches(route: MediaRoute2Info, wanted: OutputRouteSpec) =
            route.features.contains(FEATURE) &&
                (route.id == wanted.id || route.id.endsWith(":${wanted.id}"))
    }
}

@RequiresApi(Build.VERSION_CODES.R)
class OutputRouteService : MediaRoute2ProviderService() {
    companion object {
        var instance: OutputRouteService? = null
            private set
        private const val SESSION_PREFIX = "session-"
    }

    private var session: RoutingSessionInfo? = null
    private var sessionCount = 0

    override fun onCreate() {
        super.onCreate()
        instance = this
        publish()
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        super.onDestroy()
    }

    override fun onDiscoveryPreferenceChanged(preference: RouteDiscoveryPreference) {
        if (preference.shouldPerformActiveScan()) OutputRoutes.requestScan()
    }

    fun publish() {
        val current = OutputRoutes.currentId
        notifyRoutes(OutputRoutes.routes.map { routeFor(it, it.id == current) })
        val open = session ?: return
        val spec = OutputRoutes.spec
        if (spec == null || open.selectedRoutes.firstOrNull() != spec.id) {
            session = null
            notifySessionReleased(open.id)
            return
        }
        val updated = sessionFor(spec, open.id, open.clientPackageName)
        session = updated
        notifySessionUpdated(updated)
    }

    override fun onCreateSession(requestId: Long, packageName: String, routeId: String, sessionHints: Bundle?) {
        val route = OutputRoutes.routes.firstOrNull { it.id == routeId }
        if (packageName != this.packageName || route == null) {
            notifyRequestFailed(requestId, REASON_ROUTE_NOT_AVAILABLE)
            return
        }
        if (OutputRoutes.currentId != routeId) OutputRoutes.pickedBySystem(routeId)
        session?.let { notifySessionReleased(it.id) }
        sessionCount++
        val created = sessionFor(route, "$SESSION_PREFIX$sessionCount-$routeId", packageName)
        session = created
        notifySessionCreated(requestId, created)
    }

    override fun onReleaseSession(requestId: Long, sessionId: String) {
        if (session?.id == sessionId) session = null
        notifySessionReleased(sessionId)
    }

    override fun onSelectRoute(requestId: Long, sessionId: String, routeId: String) =
        notifyRequestFailed(requestId, REASON_INVALID_COMMAND)

    override fun onDeselectRoute(requestId: Long, sessionId: String, routeId: String) =
        notifyRequestFailed(requestId, REASON_INVALID_COMMAND)

    override fun onTransferToRoute(requestId: Long, sessionId: String, routeId: String) {
        val open = session
        val route = OutputRoutes.routes.firstOrNull { it.id == routeId }
        if (open == null || open.id != sessionId || route == null) {
            notifyRequestFailed(requestId, REASON_ROUTE_NOT_AVAILABLE)
            return
        }
        if (OutputRoutes.currentId != routeId) OutputRoutes.pickedBySystem(routeId, sameSession = true)
        val moved = sessionFor(route, open.id, open.clientPackageName)
        session = moved
        notifySessionUpdated(moved)
    }

    override fun onSetRouteVolume(requestId: Long, routeId: String, volume: Int) {
        if (routeId == OutputRoutes.currentId) OutputRoutes.onVolumeFromSystem(volume)
    }

    override fun onSetSessionVolume(requestId: Long, sessionId: String, volume: Int) =
        OutputRoutes.onVolumeFromSystem(volume)

    private fun routeFor(spec: OutputRouteSpec, current: Boolean) =
        MediaRoute2Info.Builder(spec.id, spec.name)
            .addFeature(OutputRoutes.FEATURE)
            .setVolumeHandling(
                if (current) MediaRoute2Info.PLAYBACK_VOLUME_VARIABLE else MediaRoute2Info.PLAYBACK_VOLUME_FIXED,
            )
            .setVolumeMax(OutputRoutes.VOLUME_MAX)
            .setVolume(if (current) OutputRoutes.volume else 0)
            .setConnectionState(
                if (current) MediaRoute2Info.CONNECTION_STATE_CONNECTED else MediaRoute2Info.CONNECTION_STATE_DISCONNECTED,
            )
            .build()

    private fun sessionFor(spec: OutputRouteSpec, id: String, packageName: String): RoutingSessionInfo {
        val builder = RoutingSessionInfo.Builder(id, packageName)
            .addSelectedRoute(spec.id)
            .setName(spec.name)
            .setVolumeHandling(MediaRoute2Info.PLAYBACK_VOLUME_VARIABLE)
            .setVolumeMax(OutputRoutes.VOLUME_MAX)
            .setVolume(OutputRoutes.volume)
        for (other in OutputRoutes.routes) {
            if (other.id != spec.id) builder.addTransferableRoute(other.id)
        }
        return builder.build()
    }
}
