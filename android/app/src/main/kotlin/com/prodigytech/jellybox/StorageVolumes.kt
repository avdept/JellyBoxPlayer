package com.prodigytech.jellybox

import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.os.storage.StorageManager
import java.io.File

object StorageVolumes {
    fun removable(context: Context): List<Map<String, Any?>> =
        context.getExternalFilesDirs(null).filterNotNull().mapNotNull { dir ->
            val removable = try {
                Environment.isExternalStorageRemovable(dir) &&
                    Environment.getExternalStorageState(dir) == Environment.MEDIA_MOUNTED
            } catch (e: IllegalArgumentException) {
                false
            }
            if (!removable) return@mapNotNull null
            val stat = try {
                StatFs(dir.path)
            } catch (e: IllegalArgumentException) {
                return@mapNotNull null
            }
            mapOf(
                "path" to dir.absolutePath,
                "label" to label(context, dir),
                "freeBytes" to stat.availableBytes,
                "totalBytes" to stat.totalBytes,
            )
        }

    private fun label(context: Context, dir: File): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return null
        val manager = context.getSystemService(Context.STORAGE_SERVICE) as? StorageManager
        return manager?.getStorageVolume(dir)?.getDescription(context)
    }
}
