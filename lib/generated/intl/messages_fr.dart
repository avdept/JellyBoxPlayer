// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'fr';

  static String m0(names) =>
      "${names} ajouté. Sélectionnez-le dans le menu de diffusion.";

  static String m1(count) =>
      "${Intl.plural(count, one: '1 titre ajouté à la playlist', other: '${count} titres ajoutés à la playlist')}";

  static String m2(name) => "« ${name} » ajouté à Lidarr";

  static String m3(address, service) =>
      "${address} n\'est pas un serveur ${service}";

  static String m4(count) =>
      "${Intl.plural(count, one: 'après 1 titre', other: 'après ${count} titres')}";

  static String m5(count) =>
      "${Intl.plural(count, one: '${count} album', other: '${count} albums')}";

  static String m6(count) =>
      "${Intl.plural(count, one: '1 album dans votre bibliothèque', other: '${count} albums dans votre bibliothèque')}";

  static String m7(name) => "API ${name}";

  static String m8(version) => "Version de l\'application : ${version}";

  static String m9(title) =>
      "Demander à Lidarr de rechercher à nouveau ${title} ?";

  static String m10(name) => "D\'après ${name}";

  static String m11(deviceName) =>
      "Impossible de diffuser sur ${deviceName}. Retour à cet appareil.";

  static String m12(deviceName) =>
      "${deviceName} lit maintenant autre chose. Retour à cet appareil.";

  static String m13(deviceName) =>
      "${deviceName} n\'a pas accepté toute la file d\'attente, cet appareil lui envoie donc les titres un par un. La lecture peut s\'arrêter quand le téléphone se verrouille.";

  static String m14(count) =>
      "${Intl.plural(count, one: '1 titre vérifié…', other: '${count} titres vérifiés…')}";

  static String m15(status) =>
      "Companion a répondu par une erreur (${status}).";

  static String m16(service) => "Connecter ${service}";

  static String m17(name) => "Connecté en tant que ${name}";

  static String m18(url) => "Connecté à ${url}";

  static String m19(url, version) => "Connecté à ${url} (v${version})";

  static String m20(error) => "Échec de la connexion : ${error}";

  static String m21(status) => "Connexion : ${status}";

  static String m22(email) => "Continuer en tant que ${email}";

  static String m23(name, playlist) =>
      "Impossible d\'ajouter « ${name} » à « ${playlist} »";

  static String m24(name) => "Impossible d\'ajouter « ${name} » à la playlist";

  static String m25(name) => "Impossible d\'ouvrir ${name}";

  static String m26(name) => "Impossible d\'ouvrir « ${name} »";

  static String m27(name) =>
      "Impossible d\'ajouter ${name} à la file d\'attente";

  static String m28(service, error) =>
      "Impossible de joindre ${service} : ${error}";

  static String m29(error) =>
      "Impossible de lire les paramètres de Lidarr : ${error}";

  static String m30(name) => "Impossible de lire les titres de « ${name} »";

  static String m31(error) =>
      "Impossible d\'enregistrer la pochette : ${error}";

  static String m32(error) => "Enregistrement impossible : ${error}";

  static String m33(name) =>
      "Impossible de lancer un mix instantané pour « ${name} »";

  static String m34(name) => "Impossible de lancer un mix pour « ${name} »";

  static String m35(name) => "Impossible de lire « ${name} »";

  static String m36(count) => "Appareils en ligne : ${count}";

  static String m37(count) =>
      "${Intl.plural(count, one: 'il y a 1 jour', other: 'il y a ${count} jours')}";

  static String m38(count) =>
      "${Intl.plural(count, one: '${count} jour', other: '${count} jours')}";

  static String m39(name) => "Supprimer le téléchargement « ${name} » ?";

  static String m40(name) => "Supprimer « ${name} » ?";

  static String m41(name) => "Nom de l\'appareil : ${name}";

  static String m42(number) => "Disque ${number}";

  static String m43(name) => "Découvrir de la musique sur ${name}";

  static String m44(count) => "Téléchargement de ${count}";

  static String m45(percent) => "Téléchargement ${percent}";

  static String m46(count, size) =>
      "${Intl.plural(count, one: 'Son titre téléchargé (${size}) sera supprimé de cet appareil.', other: 'Ses ${count} titres téléchargés (${size}) seront supprimés de cet appareil.')}";

  static String m47(name) => "Activer l\'onglet « ${name} »";

  static String m48(service) =>
      "Saisissez l\'adresse de votre serveur ${service}";

  static String m49(kind, service) =>
      "Saisissez votre ${Intl.select(kind, {'apiKey': 'clé API', 'other': 'jeton utilisateur'})} ${service}";

  static String m50(service) => "Saisissez une URL d\'API ${service} valide";

  static String m51(error) => "Erreur : ${error}";

  static String m52(fans) => "${fans} fans";

  static String m53(count) =>
      "${Intl.plural(count, one: '${count} fichier', other: '${count} fichiers')}";

  static String m54(count) =>
      "${Intl.plural(count, one: '1 fichier n\'a pas été utilisé.', other: '${count} fichiers n\'ont pas été utilisés.')}";

  static String m55(source) => "Depuis ${source}";

  static String m56(count) => "${count} Go";

  static String m57(count) => "il y a ${count} h";

  static String m58(hours, minutes) => "${hours} h ${minutes} min";

  static String m59(hours) => "${hours} h";

  static String m60(count) =>
      "${Intl.plural(count, one: 'dans 1 minute', other: 'dans ${count} minutes')}";

  static String m61(name) => "Dans ${name}";

  static String m62(name) => "Dans ${name} sur cet appareil";

  static String m63(count) =>
      "${Intl.plural(count, one: '${count} élément', other: '${count} éléments')}";

  static String m64(letter) => "Aller à ${letter}";

  static String m65(kbps) => "${kbps} kbps";

  static String m66(name) =>
      "Les playlists « À l\'ouverture » changent à chaque ouverture, leurs téléchargements ne peuvent donc pas être mis à jour. Vous pouvez conserver les titres de « ${name} » actuellement sur cet appareil, ou les supprimer.";

  static String m67(year) => "Dernier jour de ${year}";

  static String m68(error) => "Last.fm a refusé la connexion : ${error}";

  static String m69(error) => "Last.fm a refusé la requête : ${error}";

  static String m70(name) => "Bibliothèque : ${name}";

  static String m71(title) => "Lidarr a ajouté « ${title} »";

  static String m72(percent) => "Ajout : ${percent} %";

  static String m73(title, percent) =>
      "Lidarr ajoute « ${title} » : ${percent} %";

  static String m74(title) => "Lidarr n\'a pas trouvé « ${title} ».";

  static String m75(title) => "Lidarr a « ${title} » mais ne le surveille pas";

  static String m76(title) => "Lidarr recherche « ${title} »";

  static String m77(profile) => "Métadonnées : ${profile}";

  static String m78(title) => "Lidarr surveille « ${title} »";

  static String m79(title) => "Lidarr surveille désormais « ${title} »";

  static String m80(profile) => "Qualité : ${profile}";

  static String m81(error) => "Échec de la requête Lidarr : ${error}";

  static String m82(folder) => "Dossier racine : ${folder}";

  static String m83(name) => "Se déconnecter de ${name} ?";

  static String m84(name) => "Se déconnecter de ${name}";

  static String m85(host) => "Recherche sur ${host}…";

  static String m86(title) => "Recherche de « ${title} » dans Lidarr…";

  static String m87(count) => "${count} Mo";

  static String m88(count) => "${count} min";

  static String m89(count) => "il y a ${count} min";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 minute', other: '${count} minutes')}";

  static String m91(minutes) => "${minutes} min";

  static String m92(artist) =>
      "Surveiller l\'artiste indique à Lidarr de surveiller tous les albums de ${artist}, pas seulement celui-ci. Lidarr continuera aussi d\'ajouter les nouvelles sorties dès leur parution.";

  static String m93(name) => "Plus de ${name}";

  static String m94(name) => "« ${name} » est déjà dans Lidarr";

  static String m95(name) => "Groupe ${name}";

  static String m96(name) => "Mix ${name}";

  static String m97(name) => "Radio ${name}";

  static String m98(name) => "« ${name} » sera supprimé de cet appareil.";

  static String m99(name) => "Mix de ${name}";

  static String m100(name) =>
      "Les nouveaux téléchargements sont enregistrés sur ${name}";

  static String m101(host) =>
      "Aucun appareil DLNA n\'a répondu à l\'adresse ${host}. Vérifiez l\'adresse ou saisissez l\'URL complète de son fichier de description.";

  static String m102(name) =>
      "Aucun téléchargement dans ${name} pour l\'instant.";

  static String m103(name) => "Aucun mix disponible pour « ${name} »";

  static String m104(name, query) =>
      "Aucun résultat dans ${name} pour « ${query} »";

  static String m105(query) => "Aucun résultat pour « ${query} »";

  static String m106(name) => "Aucun titre trouvé pour « ${name} »";

  static String m107(host) => "Injoignable à l\'adresse ${host}";

  static String m108(url) => "Rien ne répond à l\'adresse ${url}.";

  static String m109(name) => "Rien à ajouter depuis « ${name} »";

  static String m110(name) => "Rien à lire pour « ${name} »";

  static String m111(name) => "Rien à lire dans « ${name} »";

  static String m112(name) =>
      "Rien à ajouter à la file d\'attente dans « ${name} »";

  static String m113(name) => "Rien à reprendre dans « ${name} »";

  static String m114(date) =>
      "Les titres téléchargés ne sont pas mis à jour pour les playlists « À l\'ouverture ». Dernière mise à jour : ${date}.";

  static String m115(name) => "Associé à ${name}";

  static String m116(name, url) => "Associé à ${name} (${url})";

  static String m117(date) => "Épinglé le ${date}";

  static String m118(count) =>
      "${Intl.plural(count, one: 'Écouté une fois ces 30 derniers jours', other: 'Écouté ${count} fois ces 30 derniers jours')}";

  static String m119(count) =>
      "${Intl.plural(count, one: 'Écouté une fois cette semaine', other: 'Écouté ${count} fois cette semaine')}";

  static String m120(name) => "Lecture sur ${name}";

  static String m121(name) => "Lecture sur ${name}. Choisir un appareil";

  static String m122(count) =>
      "${Intl.plural(count, one: '${count} playlist', other: '${count} playlists')}";

  static String m123(name) =>
      "Les téléchargements ne peuvent être enregistrés sur ${name} que s\'il n\'y a aucun téléchargement sur cet appareil, y compris ceux de vos autres serveurs et comptes. Supprimez-les, puis modifiez ce paramètre.";

  static String m124(name) => "Supprimer ${name}";

  static String m125(name) => "Supprimer ${name} ?";

  static String m126(name) => "« ${name} » supprimé des téléchargements";

  static String m127(name) => "« ${name} » supprimé";

  static String m128(song) => "Reprendre · ${song}";

  static String m129(name) => "« ${name} » enregistrée sur votre serveur";

  static String m130(count) => "Tout voir (${count})";

  static String m131(host) =>
      "${host} utilise un certificat auto-signé, son identité ne peut donc pas être vérifiée automatiquement.";

  static String m132(name) => "Serveur : ${name}";

  static String m133(kind, service) =>
      "${service} a refusé ${Intl.select(kind, {'apiKey': 'la clé API enregistrée', 'other': 'le jeton utilisateur enregistré'})}. Reconnectez-vous avec un nouveau.";

  static String m134(kind, service) =>
      "${service} n\'a pas accepté ${Intl.select(kind, {'apiKey': 'cette clé API', 'other': 'ce jeton utilisateur'})}";

  static String m135(count) =>
      "${Intl.plural(count, one: 'Envoyer les détails de l\'appareil DLNA de votre réseau ? Ils restent privés et servent uniquement à bien prendre en charge les différents fabricants.', other: 'Envoyer les détails des ${count} appareils DLNA de votre réseau ? Ils restent privés et servent uniquement à bien prendre en charge les différents fabricants.')}";

  static String m136(count) => "Afficher les ${count} titres";

  static String m137(count) =>
      "${Intl.plural(count, one: 'Afficher 1 pochette animée masquée', other: 'Afficher ${count} pochettes animées masquées')}";

  static String m138(count) =>
      "${Intl.plural(count, one: 'Au moins 1 titre correspond', other: 'Au moins ${count} titres correspondent')}";

  static String m139(count, kept) =>
      "${Intl.plural(count, one: 'Au moins 1 titre correspond, ${kept} conservé(s)', other: 'Au moins ${count} titres correspondent, ${kept} conservés')}";

  static String m140(count) =>
      "${Intl.plural(count, one: '1 titre correspond', other: '${count} titres correspondent')}";

  static String m141(count, kept) =>
      "${Intl.plural(count, one: '1 titre correspond, ${kept} conservé(s)', other: '${count} titres correspondent, ${kept} conservés')}";

  static String m142(mode) => "Actualisation : ${mode}";

  static String m143(artist) => "Titre • ${artist}";

  static String m144(count) =>
      "${Intl.plural(count, one: '${count} titre', other: '${count} titres')}";

  static String m145(field, direction) => "Par ${field} · ${direction}";

  static String m146(count) =>
      "${Intl.plural(count, one: '1 étoile', other: '${count} étoiles')}";

  static String m147(free, total) => "${free} libres sur ${total}.";

  static String m148(count) =>
      "${Intl.plural(count, one: '1 titre', other: '${count} titres')}";

  static String m149(host) =>
      "JellyBox fera désormais confiance à ${host}, même si son certificat change. Ne continuez que s\'il s\'agit de votre serveur.";

  static String m150(defaultName) =>
      "Les autres appareils voient ce nom dans le sélecteur d\'appareils de continuité. Laissez vide pour utiliser « ${defaultName} ».";

  static String m151(name) => "${name} est maintenant connecté à votre compte.";

  static String m152(host) =>
      "${host} utilise un certificat qui ne peut pas être vérifié automatiquement.";

  static String m153(version) => "JellyBox ${version} est disponible";

  static String m154(when) => "Mis à jour ${when}";

  static String m155(sent, total) => "Envoi de ${sent} sur ${total}";

  static String m156(userName, serverName) => "${userName} sur ${serverName}";

  static String m157(version, build) => "Version ${version} (${build})";

  static String m158(version) => "Version ${version}";

  static String m159(source) => "Voir sur ${source}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("À propos"),
    "aboutSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Confidentialité, nouveautés, version",
    ),
    "accentColour": MessageLookupByLibrary.simpleMessage("Couleur d\'accent"),
    "accounts": MessageLookupByLibrary.simpleMessage("Comptes"),
    "add": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "addAnotherCopy": MessageLookupByLibrary.simpleMessage(
      "Ajouter une autre copie",
    ),
    "addDlnaDevice": MessageLookupByLibrary.simpleMessage(
      "Ajouter un appareil DLNA",
    ),
    "addDlnaDeviceByAddress": MessageLookupByLibrary.simpleMessage(
      "Ajouter un appareil DLNA par adresse",
    ),
    "addDlnaDeviceNote": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'adresse IP de l\'appareil. S\'il est introuvable, saisissez plutôt l\'URL complète de son fichier de description.",
    ),
    "addFiles": MessageLookupByLibrary.simpleMessage("Ajouter des fichiers"),
    "addFolder": MessageLookupByLibrary.simpleMessage("Ajouter un dossier"),
    "addGroup": MessageLookupByLibrary.simpleMessage("Ajouter un groupe"),
    "addNew": MessageLookupByLibrary.simpleMessage("Nouveau"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Ajouter un profil"),
    "addProfileFrom": MessageLookupByLibrary.simpleMessage(
      "Ajouter un profil depuis",
    ),
    "addRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Ajouter une adresse distante",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Ajouter une règle"),
    "addServer": MessageLookupByLibrary.simpleMessage("Ajouter un serveur"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Ajouter aux favoris",
    ),
    "addToLidarr": MessageLookupByLibrary.simpleMessage("Ajouter à Lidarr"),
    "addToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Ajouter à une playlist",
    ),
    "addToQueue": MessageLookupByLibrary.simpleMessage(
      "Ajouter à la file d\'attente",
    ),
    "added": MessageLookupByLibrary.simpleMessage("Ajouté"),
    "addedRenderersSnack": m0,
    "addedSongsToPlaylist": m1,
    "addedToLidarr": m2,
    "addedToQueue": MessageLookupByLibrary.simpleMessage(
      "Ajouté à la file d\'attente",
    ),
    "addedToYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Ajouté à votre bibliothèque",
    ),
    "adding": MessageLookupByLibrary.simpleMessage("Ajout…"),
    "address": MessageLookupByLibrary.simpleMessage("Adresse"),
    "addressDidNotAnswer": MessageLookupByLibrary.simpleMessage(
      "Cette adresse n\'a pas répondu.",
    ),
    "addressDifferentServer": MessageLookupByLibrary.simpleMessage(
      "Cette adresse répond comme un autre serveur.",
    ),
    "addressIsNotServiceServer": m3,
    "addresses": MessageLookupByLibrary.simpleMessage("Adresses"),
    "afterSongsCount": m4,
    "afterThisSong": MessageLookupByLibrary.simpleMessage("après ce titre"),
    "airplayAndBluetooth": MessageLookupByLibrary.simpleMessage(
      "AirPlay et Bluetooth",
    ),
    "album": MessageLookupByLibrary.simpleMessage("Album"),
    "albumAlreadyInLibrary": MessageLookupByLibrary.simpleMessage(
      "Cet album est déjà dans votre bibliothèque.",
    ),
    "albumArtTintSetting": MessageLookupByLibrary.simpleMessage(
      "Teinter les pages d\'album aux couleurs de la pochette",
    ),
    "albumArtist": MessageLookupByLibrary.simpleMessage("Artiste de l\'album"),
    "albumArtistField": MessageLookupByLibrary.simpleMessage(
      "Artiste de l\'album",
    ),
    "albumArtists": MessageLookupByLibrary.simpleMessage("Artistes d\'album"),
    "albumRating": MessageLookupByLibrary.simpleMessage("Note de l\'album"),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsCount": m5,
    "albumsInYourLibrary": m6,
    "allAlbumsWillBeMonitored": MessageLookupByLibrary.simpleMessage(
      "Tous les albums seront surveillés",
    ),
    "allDone": MessageLookupByLibrary.simpleMessage("Tout est terminé"),
    "allFilter": MessageLookupByLibrary.simpleMessage("Tout"),
    "allLibraries": MessageLookupByLibrary.simpleMessage(
      "Toutes les bibliothèques",
    ),
    "allLibrariesChoiceSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher « Toutes les bibliothèques » dans le sélecteur de bibliothèque",
    ),
    "allMusic": MessageLookupByLibrary.simpleMessage("Toute la musique"),
    "allSongs": MessageLookupByLibrary.simpleMessage("Tous les titres"),
    "alreadyInLidarr": MessageLookupByLibrary.simpleMessage("Déjà dans Lidarr"),
    "alreadyInLidarrLower": MessageLookupByLibrary.simpleMessage(
      "déjà dans Lidarr",
    ),
    "alreadyInThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Déjà dans cette playlist",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Toujours"),
    "alwaysShowControls": MessageLookupByLibrary.simpleMessage(
      "Toujours afficher les commandes",
    ),
    "animationSpeed": MessageLookupByLibrary.simpleMessage(
      "Vitesse d\'animation",
    ),
    "anotherServer": MessageLookupByLibrary.simpleMessage("Autre serveur"),
    "apiKey": MessageLookupByLibrary.simpleMessage("Clé API"),
    "apiKeyUnsupported": MessageLookupByLibrary.simpleMessage(
      "Ce serveur ne prend pas en charge les clés API. Connectez-vous avec votre mot de passe.",
    ),
    "apiUrl": MessageLookupByLibrary.simpleMessage("URL de l\'API"),
    "apiWithName": m7,
    "app": MessageLookupByLibrary.simpleMessage("Application"),
    "appFont": MessageLookupByLibrary.simpleMessage("Police de l\'application"),
    "appLogSubtitle": MessageLookupByLibrary.simpleMessage(
      "Un journal de la lecture, des connexions et des erreurs des derniers jours. Joignez-le lorsque vous signalez un problème. Il contient les adresses de vos serveurs et des titres de morceaux.",
    ),
    "appVersionLabel": m8,
    "appearsOn": MessageLookupByLibrary.simpleMessage("Apparaît sur"),
    "approveOnCompanion": MessageLookupByLibrary.simpleMessage(
      "Approuver dans Companion",
    ),
    "artist": MessageLookupByLibrary.simpleMessage("Artiste"),
    "artistOnAlbums": MessageLookupByLibrary.simpleMessage(
      "Artiste affiché sur les albums",
    ),
    "artistPage": MessageLookupByLibrary.simpleMessage("Page artiste"),
    "artistPopularHiddenSetting": MessageLookupByLibrary.simpleMessage(
      "Masquer les titres populaires et la dernière sortie",
    ),
    "artistRating": MessageLookupByLibrary.simpleMessage("Note de l\'artiste"),
    "artists": MessageLookupByLibrary.simpleMessage("Artistes"),
    "artistsTab": MessageLookupByLibrary.simpleMessage("Onglet Artistes"),
    "artistsYouDontTrack": MessageLookupByLibrary.simpleMessage(
      "Artistes hors de votre bibliothèque",
    ),
    "artworkAccentSetting": MessageLookupByLibrary.simpleMessage(
      "Adapter la couleur des boutons au titre en cours",
    ),
    "askLidarrSearchAgain": m9,
    "asleep": MessageLookupByLibrary.simpleMessage("En veille"),
    "aurora": MessageLookupByLibrary.simpleMessage("Aurore"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoDiscovering": MessageLookupByLibrary.simpleMessage(
      "Recherche automatique...",
    ),
    "automatic": MessageLookupByLibrary.simpleMessage("Automatique"),
    "availableToConnect": MessageLookupByLibrary.simpleMessage(
      "Connexion possible",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Retour"),
    "background": MessageLookupByLibrary.simpleMessage("Arrière-plan"),
    "basedOn": m10,
    "betaBadge": MessageLookupByLibrary.simpleMessage("BÊTA"),
    "broadcasts": MessageLookupByLibrary.simpleMessage("Émissions"),
    "browse": MessageLookupByLibrary.simpleMessage("Parcourir"),
    "browseGenres": MessageLookupByLibrary.simpleMessage(
      "Parcourir les genres",
    ),
    "browseTabs": MessageLookupByLibrary.simpleMessage("Onglets de Parcourir"),
    "buyMeACoffee": MessageLookupByLibrary.simpleMessage("Offrez-moi un café"),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAhead": MessageLookupByLibrary.simpleMessage(
      "Mise en cache anticipée",
    ),
    "cacheEmptied": MessageLookupByLibrary.simpleMessage("Cache vidé"),
    "cacheLimit": MessageLookupByLibrary.simpleMessage("Limite du cache"),
    "cachedTrack": MessageLookupByLibrary.simpleMessage("Titre en cache"),
    "cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "cancelAll": MessageLookupByLibrary.simpleMessage("Tout annuler"),
    "cancelPairing": MessageLookupByLibrary.simpleMessage(
      "Annuler l\'association",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Annulé"),
    "carTakesQueueSetting": MessageLookupByLibrary.simpleMessage(
      "Reprendre ici la file d\'attente de l\'autre appareil quand la voiture se connecte",
    ),
    "cards": MessageLookupByLibrary.simpleMessage("Cartes"),
    "castFailed": m11,
    "castFailureReported": MessageLookupByLibrary.simpleMessage(
      "Un rapport d\'erreur a été envoyé et Alex va vérifier si cet appareil peut être pris en charge.",
    ),
    "castTakenOver": m12,
    "castTrackByTrack": m13,
    "casting": MessageLookupByLibrary.simpleMessage("Diffusion"),
    "cellular": MessageLookupByLibrary.simpleMessage("Données mobiles"),
    "certificateNotTrusted": MessageLookupByLibrary.simpleMessage(
      "Le certificat de sécurité du serveur n\'est pas approuvé.",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Modifier"),
    "changeHomeAddress": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'adresse locale",
    ),
    "changeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Modifier l\'adresse distante",
    ),
    "changeServer": MessageLookupByLibrary.simpleMessage("Changer de serveur"),
    "changelog": MessageLookupByLibrary.simpleMessage("Nouveautés"),
    "checkConnectionAndTryAgain": MessageLookupByLibrary.simpleMessage(
      "Vérifiez votre connexion et réessayez.",
    ),
    "checkedSongs": m14,
    "checking": MessageLookupByLibrary.simpleMessage("Vérification…"),
    "checkingDownloadedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Vérification des modifications des playlists téléchargées.",
    ),
    "checkingYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Vérification de votre bibliothèque…",
    ),
    "choose": MessageLookupByLibrary.simpleMessage("Choisir"),
    "chooseALibrary": MessageLookupByLibrary.simpleMessage(
      "Choisir une bibliothèque",
    ),
    "chooseAllForOtherResults": MessageLookupByLibrary.simpleMessage(
      "Choisissez « tout » pour voir les autres résultats.",
    ),
    "chooseLidarrRootFolderFirst": MessageLookupByLibrary.simpleMessage(
      "Choisissez d\'abord un dossier racine pour Lidarr dans les Paramètres.",
    ),
    "chooseWhichArtistsToBrowse": MessageLookupByLibrary.simpleMessage(
      "Choisir les artistes à parcourir",
    ),
    "christmasEveGreeting": MessageLookupByLibrary.simpleMessage(
      "Bonjour, c\'est Alex, le développeur de JellyBox. J\'espère que votre soirée sera calme, chaleureuse et pleine de bonne musique. Merci d\'avoir JellyBox à vos côtés.",
    ),
    "classicLook": MessageLookupByLibrary.simpleMessage("Apparence classique"),
    "clear": MessageLookupByLibrary.simpleMessage("Effacer"),
    "clearImageCache": MessageLookupByLibrary.simpleMessage(
      "Vider le cache des images",
    ),
    "clearImageCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Vider le cache des images ?",
    ),
    "clearImageCacheWarning": MessageLookupByLibrary.simpleMessage(
      "Les pochettes seront à nouveau téléchargées depuis votre serveur au fil de votre navigation.",
    ),
    "clearQueue": MessageLookupByLibrary.simpleMessage(
      "Vider la file d\'attente",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Effacer la recherche"),
    "close": MessageLookupByLibrary.simpleMessage("Fermer"),
    "closeFilter": MessageLookupByLibrary.simpleMessage("Fermer le filtre"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Fermer les paroles"),
    "closeMenu": MessageLookupByLibrary.simpleMessage("Fermer le menu"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Fermer le lecteur"),
    "cloudConnectNote": MessageLookupByLibrary.simpleMessage(
      "Appuyer sur Se connecter crée un nouveau compte ou vous connecte à votre compte existant.",
    ),
    "cloudSignInIntro": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous pour écouter sur tous vos appareils : commencez sur l\'un, continuez sur un autre.",
    ),
    "code": MessageLookupByLibrary.simpleMessage("Code"),
    "codeCopied": MessageLookupByLibrary.simpleMessage("Code copié"),
    "codeExpiredStartAgain": MessageLookupByLibrary.simpleMessage(
      "Le code a expiré. Recommencez.",
    ),
    "codeWorksFor10Minutes": MessageLookupByLibrary.simpleMessage(
      "Le code est valable 10 minutes.",
    ),
    "collapseSidebar": MessageLookupByLibrary.simpleMessage(
      "Réduire la barre latérale",
    ),
    "colorTheme": MessageLookupByLibrary.simpleMessage("Thème de couleur"),
    "companionAnsweredWithError": m15,
    "companionForgotDevice": MessageLookupByLibrary.simpleMessage(
      "Companion ne reconnaît plus cet appareil. Associez-le à nouveau.",
    ),
    "companionIntro": MessageLookupByLibrary.simpleMessage(
      "JellyBox Companion est un plugin qui vous permet d\'envoyer de la musique sur votre serveur directement depuis l\'application, par glisser-déposer. Il découpe aussi les images CUE en fichiers séparés.",
    ),
    "companionNotSetUp": MessageLookupByLibrary.simpleMessage(
      "L\'intégration JellyBox Companion n\'est pas configurée.",
    ),
    "companionPairingCodeNote": MessageLookupByLibrary.simpleMessage(
      "Sur la page de Companion, ouvrez Paramètres > Appareils et saisissez ce code :",
    ),
    "companionRejectedUpload": MessageLookupByLibrary.simpleMessage(
      "Companion n\'a pas accepté l\'envoi.",
    ),
    "companionUnreachable": MessageLookupByLibrary.simpleMessage(
      "Impossible de joindre Companion. Vérifiez qu\'il est en cours d\'exécution et que l\'adresse est correcte.",
    ),
    "compilations": MessageLookupByLibrary.simpleMessage("Compilations"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirmer"),
    "connect": MessageLookupByLibrary.simpleMessage("Se connecter"),
    "connectLidarrFirst": MessageLookupByLibrary.simpleMessage(
      "Connectez d\'abord votre serveur Lidarr.",
    ),
    "connectService": m16,
    "connectToJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Se connecter à Jellybox Link",
    ),
    "connectToPlayOnOtherDevices": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous pour écouter sur vos autres appareils",
    ),
    "connectedAs": m17,
    "connectedTo": m18,
    "connectedToADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Connecté à un autre serveur",
    ),
    "connectedToJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Connecté à Jellybox Link",
    ),
    "connectedToVersion": m19,
    "connecting": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "connectingFailed": m20,
    "connection": MessageLookupByLibrary.simpleMessage("Connexion"),
    "connectionProblem": MessageLookupByLibrary.simpleMessage(
      "Problème de connexion",
    ),
    "connectionSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link, qualité de streaming, cache, téléchargements",
    ),
    "connectionStatus": m21,
    "contentUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Fréquence de mise à jour",
    ),
    "contentUpdateIntervalNote": MessageLookupByLibrary.simpleMessage(
      "Fréquence à laquelle la page d\'accueil s\'actualise et les playlists téléchargées vérifient les modifications sur votre serveur.",
    ),
    "continueAs": m22,
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continuer"),
    "continuityExperimental": MessageLookupByLibrary.simpleMessage(
      "Cette fonctionnalité est actuellement expérimentale : des bugs, des problèmes et des délais sont possibles.",
    ),
    "continuityNotAvailable": MessageLookupByLibrary.simpleMessage(
      "Continuité indisponible",
    ),
    "continuityNotYet": MessageLookupByLibrary.simpleMessage(
      "Ce qui ne fonctionne pas encore : vous ne pouvez pas réveiller un téléphone en veille. Si votre téléphone lit de la musique, vous pouvez le contrôler même lorsqu\'il est verrouillé, mais si vous avez mis la lecture en pause ou si l\'application n\'était pas du tout lancée, il n\'est pour l\'instant pas possible de l\'activer et de lancer la lecture. Cela arrivera dans une prochaine version.",
    ),
    "continuityPrivacy": MessageLookupByLibrary.simpleMessage(
      "AUCUNE donnée n\'est partagée avec des tiers. Votre contenu reste sur vos appareils ; cet outil se contente de coordonner quel appareil joue et d\'envoyer des identifiants d\'éléments entre vos appareils.",
    ),
    "continuityRemoteControl": MessageLookupByLibrary.simpleMessage(
      "Cette fonctionnalité vous permet aussi de contrôler à distance vos autres appareils connectés : lecture, position, file d\'attente, volume.",
    ),
    "continuityReport": MessageLookupByLibrary.simpleMessage(
      "Merci de signaler tout problème sur Discord ou via les issues GitHub.",
    ),
    "continuityWhatItDoes": MessageLookupByLibrary.simpleMessage(
      "Merci d\'essayer la fonctionnalité de continuité. Elle vous permet de transférer la lecture entre vos appareils connectés : téléphones, ordinateurs, etc.",
    ),
    "conversionFormat": MessageLookupByLibrary.simpleMessage(
      "Format de conversion",
    ),
    "conversionFormatNote": MessageLookupByLibrary.simpleMessage(
      "Format dans lequel votre serveur convertit les titres, pour le streaming et les téléchargements. À débit égal, Opus sonne mieux qu\'AAC ou MP3. Les titres qui doivent rester sans perte ne sont pas concernés.",
    ),
    "conversionFormatNoteApple": MessageLookupByLibrary.simpleMessage(
      "Format dans lequel votre serveur convertit les titres téléchargés et mis en cache. À débit égal, Opus sonne mieux qu\'AAC ou MP3. Le streaming reste en AAC sur cet appareil, avec un débit 1,5 fois plus élevé pour compenser.",
    ),
    "converting": MessageLookupByLibrary.simpleMessage("Conversion…"),
    "copied": MessageLookupByLibrary.simpleMessage("Copié"),
    "copyCode": MessageLookupByLibrary.simpleMessage("Copier le code"),
    "copyingIntoLibrary": MessageLookupByLibrary.simpleMessage(
      "Copie dans votre bibliothèque…",
    ),
    "cornerRounding": MessageLookupByLibrary.simpleMessage("Arrondi des coins"),
    "couldNotAddNameToPlaylist": m23,
    "couldNotAddToPlaylist": m24,
    "couldNotCreatePlaylist": MessageLookupByLibrary.simpleMessage(
      "Impossible de créer la playlist",
    ),
    "couldNotGetACode": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'obtenir un code.",
    ),
    "couldNotLoadAlbums": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les albums.",
    ),
    "couldNotLoadList": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger la liste.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les paroles",
    ),
    "couldNotLoadSection": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger cette section.",
    ),
    "couldNotLoadSongs": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger les titres.",
    ),
    "couldNotLoadTapToRetry": MessageLookupByLibrary.simpleMessage(
      "Échec du chargement · touchez pour réessayer",
    ),
    "couldNotLoadThisAlbum": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger cet album.",
    ),
    "couldNotLoadThisGenre": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger ce genre.",
    ),
    "couldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger cette liste",
    ),
    "couldNotLoadThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger cette playlist.",
    ),
    "couldNotLoadThisSection": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger cette section",
    ),
    "couldNotOpen": m25,
    "couldNotOpenQuoted": m26,
    "couldNotQueue": m27,
    "couldNotReachService": m28,
    "couldNotReadDownloads": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire vos téléchargements.",
    ),
    "couldNotReadLidarrRootFolders": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire les dossiers racines de Lidarr.",
    ),
    "couldNotReadLidarrSettings": m29,
    "couldNotReadSongsOf": m30,
    "couldNotRefreshShowingLastResult": MessageLookupByLibrary.simpleMessage(
      "Actualisation impossible. Affichage du dernier résultat.",
    ),
    "couldNotSaveCover": m31,
    "couldNotSaveError": m32,
    "couldNotSavePlaylistToServer": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'enregistrer la playlist sur votre serveur.",
    ),
    "couldNotShuffleYourSongs": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire vos titres en aléatoire",
    ),
    "couldNotStartInstantMixFor": m33,
    "couldNotStartMixFor": m34,
    "couldNotStartPlaying": m35,
    "couldNotTakeOver": MessageLookupByLibrary.simpleMessage(
      "Reprise impossible",
    ),
    "cover": MessageLookupByLibrary.simpleMessage("Pochette"),
    "coverColours": MessageLookupByLibrary.simpleMessage("Couleurs"),
    "coverFont": MessageLookupByLibrary.simpleMessage("Police"),
    "coverFontSize": MessageLookupByLibrary.simpleMessage("Taille de police"),
    "coverIcon": MessageLookupByLibrary.simpleMessage("Icône"),
    "coverOverVideoSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher la pochette sur l\'arrière-plan vidéo",
    ),
    "coverShape": MessageLookupByLibrary.simpleMessage("Forme"),
    "coverTitleBottom": MessageLookupByLibrary.simpleMessage("Bas"),
    "coverTitleCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "coverTitleHidden": MessageLookupByLibrary.simpleMessage("Masqué"),
    "coverTitlePosition": MessageLookupByLibrary.simpleMessage("Position"),
    "coverTitleTop": MessageLookupByLibrary.simpleMessage("Haut"),
    "create": MessageLookupByLibrary.simpleMessage("Créer"),
    "createAKey": MessageLookupByLibrary.simpleMessage("Créer une clé"),
    "createGithubIssue": MessageLookupByLibrary.simpleMessage(
      "Créer une issue GitHub",
    ),
    "createGithubIssueSubtitle": MessageLookupByLibrary.simpleMessage(
      "Signaler un bug ou suggérer une fonctionnalité",
    ),
    "createKeyOnRocksky": MessageLookupByLibrary.simpleMessage(
      "Créer une clé sur rocksky.app",
    ),
    "createLastFmApiAccount": MessageLookupByLibrary.simpleMessage(
      "Créer un compte API sur last.fm",
    ),
    "createPlaylist": MessageLookupByLibrary.simpleMessage("Créer la playlist"),
    "currentMarker": MessageLookupByLibrary.simpleMessage("Actuel"),
    "currentOnlineDevices": m36,
    "dateAdded": MessageLookupByLibrary.simpleMessage("Date d\'ajout"),
    "dateAddedField": MessageLookupByLibrary.simpleMessage("Date d\'ajout"),
    "dateLiked": MessageLookupByLibrary.simpleMessage("Date du like"),
    "daysAgo": m37,
    "daysCount": m38,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Onglet par défaut de Parcourir",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Page de démarrage",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "deleteDownloadQuestion": MessageLookupByLibrary.simpleMessage(
      "Supprimer le téléchargement ?",
    ),
    "deleteDownloadedNameQuestion": m39,
    "deleteNameQuestion": m40,
    "deletePlaylist": MessageLookupByLibrary.simpleMessage(
      "Supprimer la playlist",
    ),
    "deleteSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "Supprimer la playlist intelligente",
    ),
    "deleteSmartPlaylistDownloadedNote": MessageLookupByLibrary.simpleMessage(
      "Ses règles et ses téléchargements sur cet appareil sont supprimés. Les titres restent dans votre bibliothèque.",
    ),
    "deleteSmartPlaylistNote": MessageLookupByLibrary.simpleMessage(
      "Ses règles sont supprimées. Les titres restent dans votre bibliothèque.",
    ),
    "deviceListSentThankYou": MessageLookupByLibrary.simpleMessage(
      "Liste des appareils envoyée. Merci !",
    ),
    "deviceName": MessageLookupByLibrary.simpleMessage("Nom de l\'appareil"),
    "deviceNameFormNote": MessageLookupByLibrary.simpleMessage(
      "Les autres appareils voient ce nom dans le sélecteur d\'appareils de continuité. Laissez vide pour utiliser le nom par défaut.",
    ),
    "deviceNameLabel": m41,
    "deviceNameNote": MessageLookupByLibrary.simpleMessage(
      "Nom de cet appareil dans le sélecteur d\'appareils de continuité.",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disableAutoGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Désactiver les playlists générées automatiquement",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "discNumber": m42,
    "discogsArtist": MessageLookupByLibrary.simpleMessage("Artiste Discogs"),
    "discogsMaster": MessageLookupByLibrary.simpleMessage("Master Discogs"),
    "discogsRelease": MessageLookupByLibrary.simpleMessage("Sortie Discogs"),
    "disconnect": MessageLookupByLibrary.simpleMessage("Déconnecter"),
    "discordAlbumArtNote": MessageLookupByLibrary.simpleMessage(
      "Les pochettes sont recherchées sur MusicBrainz par album et par artiste, elles peuvent donc différer de celles de votre serveur.",
    ),
    "discordAlbumArtSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher les pochettes d\'album sur Discord",
    ),
    "discordPresenceSetting": MessageLookupByLibrary.simpleMessage(
      "Partager ce que j\'écoute sur Discord",
    ),
    "discover": MessageLookupByLibrary.simpleMessage("Découvrir"),
    "discoverMusicOn": m43,
    "dismiss": MessageLookupByLibrary.simpleMessage("Ignorer"),
    "donate": MessageLookupByLibrary.simpleMessage("Faire un don"),
    "donateIntro": MessageLookupByLibrary.simpleMessage(
      "Bonjour, je suis Alex, le développeur de JellyBox. J\'y travaille chaque jour pour proposer de nouvelles fonctionnalités et des améliorations. Si vous vous êtes déjà demandé comment dire merci, un simple café en dit plus que tout le reste.",
    ),
    "donateSubtitle": MessageLookupByLibrary.simpleMessage(
      "Cela m\'aidera à acheter de nouveaux appareils pour développer et tester l\'application",
    ),
    "done": MessageLookupByLibrary.simpleMessage("Terminé"),
    "download": MessageLookupByLibrary.simpleMessage("Télécharger"),
    "downloadLocationNote": MessageLookupByLibrary.simpleMessage(
      "Vous ne pouvez modifier ce paramètre que si vous n\'avez aucun téléchargement.",
    ),
    "downloadQuality": MessageLookupByLibrary.simpleMessage(
      "Qualité de téléchargement",
    ),
    "downloadQualityNote": MessageLookupByLibrary.simpleMessage(
      "Les titres au-delà de la limite sont convertis par votre serveur avant d\'être enregistrés. S\'applique uniquement aux nouveaux téléchargements.",
    ),
    "downloadSettings": MessageLookupByLibrary.simpleMessage(
      "Réglages des téléchargements",
    ),
    "downloadSyncNote": MessageLookupByLibrary.simpleMessage(
      "Les playlists téléchargées suivent votre serveur : les nouveaux titres sont téléchargés et les titres retirés sont supprimés. Sinon, cela ne se fait qu\'en Wi-Fi.",
    ),
    "downloadSyncOnCellularSetting": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour les playlists téléchargées via les données mobiles",
    ),
    "downloadTo": MessageLookupByLibrary.simpleMessage("Enregistrer sur"),
    "downloaded": MessageLookupByLibrary.simpleMessage("Téléchargé"),
    "downloadedToThisDevice": MessageLookupByLibrary.simpleMessage(
      "Téléchargé sur cet appareil",
    ),
    "downloadingCount": m44,
    "downloadingPercent": m45,
    "downloads": MessageLookupByLibrary.simpleMessage("Téléchargements"),
    "downloadsDeletedNote": m46,
    "downloadsStillAvailable": MessageLookupByLibrary.simpleMessage(
      "Les téléchargements restent disponibles",
    ),
    "dragAndDropFilesAndFolders": MessageLookupByLibrary.simpleMessage(
      "Glissez-déposez vos fichiers et dossiers",
    ),
    "dropToAddToLibrary": MessageLookupByLibrary.simpleMessage(
      "Déposer pour ajouter à votre bibliothèque",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Modifier"),
    "editCover": MessageLookupByLibrary.simpleMessage("Modifier la pochette"),
    "editRules": MessageLookupByLibrary.simpleMessage("Modifier les règles"),
    "editSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "Modifier la playlist intelligente",
    ),
    "email": MessageLookupByLibrary.simpleMessage("E-mail"),
    "emailMe": MessageLookupByLibrary.simpleMessage("M\'écrire"),
    "emptyCache": MessageLookupByLibrary.simpleMessage("Vider le cache"),
    "emptyCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Vider le cache ?",
    ),
    "emptyCacheWarning": MessageLookupByLibrary.simpleMessage(
      "Les titres mis en cache à l\'avance pour l\'écoute hors ligne seront supprimés.",
    ),
    "enableBrowseTab": m47,
    "enablePins": MessageLookupByLibrary.simpleMessage("Activer les épingles"),
    "enabled": MessageLookupByLibrary.simpleMessage("Activé"),
    "enterANameFirst": MessageLookupByLibrary.simpleMessage(
      "Saisissez d\'abord un nom.",
    ),
    "enterAServerAddress": MessageLookupByLibrary.simpleMessage(
      "Saisir une adresse de serveur",
    ),
    "enterCompanionAddress": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'adresse du Companion",
    ),
    "enterIpOrUrl": MessageLookupByLibrary.simpleMessage(
      "Saisissez une adresse IP ou une URL.",
    ),
    "enterLastFmKeyAndSecret": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre clé API Last.fm et votre secret partagé",
    ),
    "enterLidarrAddress": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'adresse de votre serveur Lidarr",
    ),
    "enterLidarrApiKey": MessageLookupByLibrary.simpleMessage(
      "Saisissez la clé API Lidarr",
    ),
    "enterServiceServerAddress": m48,
    "enterServiceToken": m49,
    "enterTheServerAddress": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'adresse du serveur.",
    ),
    "enterValidServiceApiUrl": m50,
    "enterYourServerAddress": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'adresse de votre serveur",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EP"),
    "errorWithDetails": m51,
    "exitStudioMode": MessageLookupByLibrary.simpleMessage(
      "Quitter le mode Studio",
    ),
    "expandSidebar": MessageLookupByLibrary.simpleMessage(
      "Déplier la barre latérale",
    ),
    "experimental": MessageLookupByLibrary.simpleMessage("expérimental"),
    "expired": MessageLookupByLibrary.simpleMessage("Expiré le"),
    "expires": MessageLookupByLibrary.simpleMessage("Expire le"),
    "fanartArtistBackgroundsSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher les arrière-plans fanart.tv sur les pages d\'artiste",
    ),
    "fanartKeysNote": MessageLookupByLibrary.simpleMessage(
      "Les deux sont facultatives. Avec une clé de projet, JellyBox communique directement avec fanart.tv au lieu de passer par Jellybox Link. Une clé personnelle issue de votre profil fanart.tv affiche les nouvelles images plus tôt. Laissez les deux vides pour revenir à Jellybox Link.",
    ),
    "fanartRejectedKeys": MessageLookupByLibrary.simpleMessage(
      "fanart.tv a refusé ces clés",
    ),
    "fansCount": m52,
    "fast": MessageLookupByLibrary.simpleMessage("Rapide"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favoris"),
    "filesCount": m53,
    "filesNotUsed": m54,
    "findInThisList": MessageLookupByLibrary.simpleMessage(
      "Rechercher dans cette liste",
    ),
    "finishConnecting": MessageLookupByLibrary.simpleMessage(
      "Terminer la connexion",
    ),
    "finishedListening": MessageLookupByLibrary.simpleMessage(
      "Écoute terminée",
    ),
    "flippingCoversBehindPlayerSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher des pochettes qui se retournent derrière le lecteur",
    ),
    "floating": MessageLookupByLibrary.simpleMessage("Flottant"),
    "flowTuning": MessageLookupByLibrary.simpleMessage("Réglage du flow"),
    "fluid": MessageLookupByLibrary.simpleMessage("Fluide"),
    "forget": MessageLookupByLibrary.simpleMessage("Oublier"),
    "forgetDevice": MessageLookupByLibrary.simpleMessage("Oublier l\'appareil"),
    "forgetMixesDebug": MessageLookupByLibrary.simpleMessage(
      "Oublier les mix, redémarrer pour resynchroniser (débogage)",
    ),
    "forgotPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe oublié ?",
    ),
    "format": MessageLookupByLibrary.simpleMessage("Format"),
    "foundOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Trouvé sur MusicBrainz",
    ),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage("Souvent écoutés"),
    "fromSource": m55,
    "general": MessageLookupByLibrary.simpleMessage("Général"),
    "generalSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Langue, appareils DLNA",
    ),
    "generalSettingsSummaryWithWindow": MessageLookupByLibrary.simpleMessage(
      "Langue, fermeture de la fenêtre, appareils DLNA",
    ),
    "generateMoodCovers": MessageLookupByLibrary.simpleMessage(
      "Générer les pochettes des ambiances",
    ),
    "genre": MessageLookupByLibrary.simpleMessage("Genre"),
    "genreMix": MessageLookupByLibrary.simpleMessage("Mix par genre"),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getACode": MessageLookupByLibrary.simpleMessage("Obtenir un code"),
    "getKeysOnFanart": MessageLookupByLibrary.simpleMessage(
      "Obtenir des clés sur fanart.tv",
    ),
    "getTokenFromListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Obtenez votre jeton sur listenbrainz.org",
    ),
    "getYourToken": MessageLookupByLibrary.simpleMessage("Obtenir votre jeton"),
    "gigabytesLabel": m56,
    "githubSponsors": MessageLookupByLibrary.simpleMessage("GitHub Sponsors"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Passer hors ligne"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Passer en ligne"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Aller à l\'album"),
    "goToArtist": MessageLookupByLibrary.simpleMessage("Aller à l\'artiste"),
    "gotIt": MessageLookupByLibrary.simpleMessage("Compris"),
    "groupVolume": MessageLookupByLibrary.simpleMessage("Volume du groupe"),
    "hard": MessageLookupByLibrary.simpleMessage("Fort"),
    "hardEdges": MessageLookupByLibrary.simpleMessage("Bords nets"),
    "hideContinuityInCastPickerSetting": MessageLookupByLibrary.simpleMessage(
      "Masquer la continuité dans le sélecteur de diffusion",
    ),
    "hideFavourites": MessageLookupByLibrary.simpleMessage(
      "Masquer les favoris",
    ),
    "hideLiveCover": MessageLookupByLibrary.simpleMessage(
      "Masquer la pochette animée",
    ),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Masquer les paroles"),
    "hideLyricsAndQueue": MessageLookupByLibrary.simpleMessage(
      "Masquer les paroles et la file d\'attente",
    ),
    "hideQueue": MessageLookupByLibrary.simpleMessage(
      "Masquer la file d\'attente",
    ),
    "hideRecentReleases": MessageLookupByLibrary.simpleMessage(
      "Masquer les sorties récentes",
    ),
    "hideRecentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Masquer les écoutés récemment",
    ),
    "hideSongRatings": MessageLookupByLibrary.simpleMessage(
      "Masquer les notes des titres",
    ),
    "hideTitlesOnCustomCovers": MessageLookupByLibrary.simpleMessage(
      "Masquer les titres sur les tuiles avec une pochette personnalisée",
    ),
    "hideToTray": MessageLookupByLibrary.simpleMessage(
      "Réduire dans la zone de notification",
    ),
    "highestFirst": MessageLookupByLibrary.simpleMessage(
      "Du plus élevé au plus bas",
    ),
    "history": MessageLookupByLibrary.simpleMessage("Historique"),
    "home": MessageLookupByLibrary.simpleMessage("Accueil"),
    "homeAddress": MessageLookupByLibrary.simpleMessage("Adresse locale"),
    "homeAddressDescription": MessageLookupByLibrary.simpleMessage(
      "L\'adresse principale de ce serveur. Modifiez-la si le serveur a changé d\'IP ou de domaine ; vous restez connecté.",
    ),
    "homePage": MessageLookupByLibrary.simpleMessage("Page d\'accueil"),
    "homePageRefreshed": MessageLookupByLibrary.simpleMessage(
      "Page d\'accueil actualisée",
    ),
    "homeSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Rangées et épingles de la page d\'accueil",
    ),
    "hour": MessageLookupByLibrary.simpleMessage("Heure"),
    "hoursAgo": m57,
    "hoursMinutesShort": m58,
    "hoursShort": m59,
    "imageCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Cache des images vidé",
    ),
    "import": MessageLookupByLibrary.simpleMessage("Importer"),
    "importStartsAfterPairing": MessageLookupByLibrary.simpleMessage(
      "L\'importation commencera une fois le plugin Companion associé",
    ),
    "imports": MessageLookupByLibrary.simpleMessage("Importations"),
    "inLidarrNotMonitored": MessageLookupByLibrary.simpleMessage(
      "Dans Lidarr, non surveillé",
    ),
    "inMinutesCount": m60,
    "inNamed": m61,
    "inNamedOnThisDevice": m62,
    "inUse": MessageLookupByLibrary.simpleMessage("Utilisé"),
    "inYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Dans votre bibliothèque",
    ),
    "infinite": MessageLookupByLibrary.simpleMessage("Illimitée"),
    "infiniteFloating": MessageLookupByLibrary.simpleMessage("Flottant infini"),
    "infinitePlayback": MessageLookupByLibrary.simpleMessage("Lecture infinie"),
    "infinitePlaybackNote": MessageLookupByLibrary.simpleMessage(
      "Quand la file d\'attente arrive à sa fin, ajoute des titres similaires à ce que vous avez écouté. Suspendu tant que la répétition est activée.",
    ),
    "instantMix": MessageLookupByLibrary.simpleMessage("Mix instantané"),
    "integrations": MessageLookupByLibrary.simpleMessage("Intégrations"),
    "integrationsSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Scrobbling, pochettes, Lidarr, Companion",
    ),
    "interfaceSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Page de démarrage, listes, couleurs",
    ),
    "interfaceTitle": MessageLookupByLibrary.simpleMessage("Interface"),
    "internalStorage": MessageLookupByLibrary.simpleMessage("Stockage interne"),
    "invalidApiKey": MessageLookupByLibrary.simpleMessage(
      "Le serveur n\'a pas accepté cette clé API.",
    ),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "Identifiant ou mot de passe incorrect",
    ),
    "isPublic": MessageLookupByLibrary.simpleMessage("Publique"),
    "issuedBy": MessageLookupByLibrary.simpleMessage("Émis par"),
    "issuedTo": MessageLookupByLibrary.simpleMessage("Émis pour"),
    "itemsCount": m63,
    "jellyboxCantConnect": MessageLookupByLibrary.simpleMessage(
      "JellyBox ne parvient pas à se connecter à votre serveur",
    ),
    "jellyboxLinkNotConnected": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link non connecté",
    ),
    "jellyboxLogSubject": MessageLookupByLibrary.simpleMessage(
      "Journal JellyBox",
    ),
    "jellyboxWillReconnect": MessageLookupByLibrary.simpleMessage(
      "JellyBox se reconnectera dès que votre serveur sera accessible.",
    ),
    "join": MessageLookupByLibrary.simpleMessage("Rejoindre"),
    "joinDiscord": MessageLookupByLibrary.simpleMessage("Rejoindre le Discord"),
    "joinDiscordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Discutez avec moi (Alex, le développeur) et d\'autres utilisateurs",
    ),
    "joinGroup": MessageLookupByLibrary.simpleMessage("Rejoindre le groupe"),
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Reprendre l\'écoute"),
    "jumpToALetter": MessageLookupByLibrary.simpleMessage("Aller à une lettre"),
    "jumpToLetter": m64,
    "kbpsLabel": m65,
    "keepDownload": MessageLookupByLibrary.simpleMessage("Conserver"),
    "keepOnOpeningDownloadNote": m66,
    "keepTheDownloadQuestion": MessageLookupByLibrary.simpleMessage(
      "Conserver le téléchargement ?",
    ),
    "keepTheScreenOn": MessageLookupByLibrary.simpleMessage(
      "Garder l\'écran allumé",
    ),
    "koitoApiKeyIntro": MessageLookupByLibrary.simpleMessage(
      "Créez une clé API dans Koito sous Settings → API Keys et collez-la ici.",
    ),
    "landscapePlayer": MessageLookupByLibrary.simpleMessage(
      "Lecteur en mode paysage",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Langue"),
    "largerLyrics": MessageLookupByLibrary.simpleMessage(
      "Paroles plus grandes",
    ),
    "lastDayOfYear": m67,
    "lastFmAuthorizationExpired": MessageLookupByLibrary.simpleMessage(
      "L\'autorisation Last.fm a expiré. Recommencez.",
    ),
    "lastFmAuthorizingNote": MessageLookupByLibrary.simpleMessage(
      "Autorisez JellyBox sur la page Last.fm qui s\'est ouverte, puis revenez et appuyez sur « Terminé ».",
    ),
    "lastFmConnectNote": MessageLookupByLibrary.simpleMessage(
      "Saisissez la clé API et le secret partagé de votre compte API Last.fm. Lors de sa création, laissez vides les champs « Callback URL » et « Application homepage ». JellyBox ouvre ensuite last.fm pour que vous l\'autorisiez à scrobbler.",
    ),
    "lastFmNotAllowedYet": MessageLookupByLibrary.simpleMessage(
      "Last.fm n\'a pas encore autorisé l\'accès. Terminez dans votre navigateur, puis appuyez à nouveau sur « Terminé ».",
    ),
    "lastFmRefusedConnection": m68,
    "lastFmRefusedRequest": m69,
    "lastFmRejectedKeyAndSecret": MessageLookupByLibrary.simpleMessage(
      "Last.fm n\'a pas accepté cette clé API et ce secret",
    ),
    "lastFmRejectedSession": MessageLookupByLibrary.simpleMessage(
      "Last.fm a refusé la session enregistrée. Reconnectez-vous.",
    ),
    "lastFmWaitingForAllow": MessageLookupByLibrary.simpleMessage(
      "En attente de votre autorisation de JellyBox sur Last.fm.",
    ),
    "lastPlayed": MessageLookupByLibrary.simpleMessage("Dernière écoute"),
    "layout": MessageLookupByLibrary.simpleMessage("Disposition"),
    "leave": MessageLookupByLibrary.simpleMessage("Quitter"),
    "leaveGroup": MessageLookupByLibrary.simpleMessage("Quitter le groupe"),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Quitter le mode hors ligne",
    ),
    "left": MessageLookupByLibrary.simpleMessage("Gauche"),
    "leftSide": MessageLookupByLibrary.simpleMessage("Côté gauche"),
    "length": MessageLookupByLibrary.simpleMessage("Durée"),
    "letterRulerSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher l\'index A–Z dans les listes triées par nom",
    ),
    "libraries": MessageLookupByLibrary.simpleMessage("Bibliothèques"),
    "librariesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger vos bibliothèques.",
    ),
    "librariesOfflineMessage": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne, vos bibliothèques ne peuvent donc pas être chargées.",
    ),
    "library": MessageLookupByLibrary.simpleMessage("Bibliothèque"),
    "libraryNamed": m70,
    "lidarrAddedTitle": m71,
    "lidarrAddingPercent": m72,
    "lidarrAddsTitleAt": m73,
    "lidarrApiKeyNote": MessageLookupByLibrary.simpleMessage(
      "La clé API se trouve dans Lidarr sous Settings > General.",
    ),
    "lidarrCouldNotFind": m74,
    "lidarrFoundPickOne": MessageLookupByLibrary.simpleMessage(
      "Lidarr a trouvé ces résultats, choisissez le bon :",
    ),
    "lidarrHasTitleNotMonitored": m75,
    "lidarrHideAddButtonSetting": MessageLookupByLibrary.simpleMessage(
      "Masquer « Ajouter à Lidarr »",
    ),
    "lidarrIsSearchingFor": m76,
    "lidarrMetadataValue": m77,
    "lidarrMonitored": MessageLookupByLibrary.simpleMessage("Surveillé"),
    "lidarrMonitorsTitle": m78,
    "lidarrNotConnected": MessageLookupByLibrary.simpleMessage(
      "Lidarr n\'est pas connecté",
    ),
    "lidarrNowMonitors": m79,
    "lidarrQualityValue": m80,
    "lidarrRequestFailed": m81,
    "lidarrRootFolderValue": m82,
    "lidarrSearchOnAddSetting": MessageLookupByLibrary.simpleMessage(
      "Laisser Lidarr rechercher les nouveaux ajouts",
    ),
    "lidarrWillAdd": MessageLookupByLibrary.simpleMessage(
      "Lidarr va ajouter :",
    ),
    "like": MessageLookupByLibrary.simpleMessage("J\'aime"),
    "liked": MessageLookupByLibrary.simpleMessage("Aimé"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Titres likés"),
    "likedSongsNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Les titres likés ne sont pas téléchargés.",
    ),
    "limitSongsPerArtist": MessageLookupByLibrary.simpleMessage(
      "Limiter les titres par artiste",
    ),
    "link": MessageLookupByLibrary.simpleMessage("Associer"),
    "linkATv": MessageLookupByLibrary.simpleMessage("Associer une TV"),
    "linkPrivacyArtworkFanart": MessageLookupByLibrary.simpleMessage(
      "Les arrière-plans d\'artiste fanart.tv sont récupérés via Link uniquement avec l\'identifiant MusicBrainz de l\'artiste.",
    ),
    "linkPrivacyArtworkTitle": MessageLookupByLibrary.simpleMessage(
      "Recherche d\'images",
    ),
    "linkPrivacyContinuityIds": MessageLookupByLibrary.simpleMessage(
      "Les identifiants d\'éléments n\'ont aucune signification en dehors de votre serveur. Les titres, artistes, pochettes et l\'audio ne passent jamais par Link. Chaque appareil recherche les identifiants sur votre propre serveur.",
    ),
    "linkPrivacyContinuityLatest": MessageLookupByLibrary.simpleMessage(
      "Link conserve la dernière session pour qu\'un appareil qui se reconnecte puisse la reprendre.",
    ),
    "linkPrivacyContinuitySession": MessageLookupByLibrary.simpleMessage(
      "La session de lecture est partagée entre vos appareils : identifiants d\'éléments de votre serveur, position dans la file d\'attente, position de lecture, lecture ou pause, aléatoire, répétition et volume.",
    ),
    "linkPrivacyContinuityTitle": MessageLookupByLibrary.simpleMessage(
      "Continuité et contrôle à distance",
    ),
    "linkPrivacyRelayDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Le propriétaire du serveur peut activer les diagnostics dans le plugin pour obtenir de l\'aide sur un problème. Cela partage le nombre de requêtes, les codes de statut, les durées et les octets par flux. Cela ne partage jamais le contenu, les identifiants d\'éléments, les noms d\'utilisateur, les jetons ni les adresses IP des auditeurs, et c\'est désactivé par défaut.",
    ),
    "linkPrivacyRelayEncrypted": MessageLookupByLibrary.simpleMessage(
      "La connexion est chiffrée de bout en bout entre cette app et le plugin JellyBox Relay sur votre serveur. Le relais transmet des octets chiffrés et ne peut lire ni les requêtes, ni les identifiants de connexion, ni les noms des titres, ni l\'audio.",
    ),
    "linkPrivacyRelaySameNetwork": MessageLookupByLibrary.simpleMessage(
      "C\'est pourquoi vous devez être sur le même réseau que votre serveur pour la première connexion : l\'app et votre serveur y échangent des clés de chiffrement, et le relais n\'en apprend jamais rien. Désolé pour la gêne, mais la sécurité et la confidentialité me tiennent vraiment à cœur.",
    ),
    "linkPrivacyRelayTitle": MessageLookupByLibrary.simpleMessage(
      "Accès à distance via le relais",
    ),
    "linkSyncSetting": MessageLookupByLibrary.simpleMessage(
      "Synchroniser l\'historique d\'écoute, les points de reprise, les épingles et les paramètres de navigation avec mes autres appareils",
    ),
    "linkTvNote": MessageLookupByLibrary.simpleMessage(
      "Sur la TV, ouvrez les Paramètres et choisissez « Se connecter » sous Jellybox Link. Saisissez ici le code affiché.",
    ),
    "linking": MessageLookupByLibrary.simpleMessage("Association…"),
    "list": MessageLookupByLibrary.simpleMessage("Liste"),
    "liveCoverArt": MessageLookupByLibrary.simpleMessage("Pochettes animées"),
    "loadMore": MessageLookupByLibrary.simpleMessage("Charger plus…"),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement…"),
    "loadingPreview": MessageLookupByLibrary.simpleMessage(
      "Chargement de l\'aperçu",
    ),
    "lockTheProgressBar": MessageLookupByLibrary.simpleMessage(
      "Verrouiller la barre de progression",
    ),
    "lockTheProgressBarNote": MessageLookupByLibrary.simpleMessage(
      "Toucher la barre de progression du lecteur réduit ouvre « En cours de lecture » au lieu de changer la position. Vous pouvez toujours avancer ou reculer dans « En cours de lecture ».",
    ),
    "logOut": MessageLookupByLibrary.simpleMessage("Se déconnecter"),
    "logOutOfAllServers": MessageLookupByLibrary.simpleMessage(
      "Se déconnecter de tous les serveurs",
    ),
    "logOutOfName": m83,
    "logOutOfServer": m84,
    "logOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "Se déconnecter de ce serveur",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Identifiant"),
    "loginToLastProfile": MessageLookupByLibrary.simpleMessage(
      "Se connecter au dernier profil",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Déconnexion"),
    "look": MessageLookupByLibrary.simpleMessage("Apparence"),
    "lookingForItAt": m85,
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Recherche des paroles",
    ),
    "lookingItUpOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Recherche sur MusicBrainz…",
    ),
    "lookingOnYourNetwork": MessageLookupByLibrary.simpleMessage(
      "Recherche sur votre réseau…",
    ),
    "lookingUpInLidarr": m86,
    "lookingUpOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Recherche sur MusicBrainz",
    ),
    "lowestFirst": MessageLookupByLibrary.simpleMessage(
      "Du plus bas au plus élevé",
    ),
    "lrclibLyricsNote": MessageLookupByLibrary.simpleMessage(
      "Quand votre serveur n\'a pas les paroles d\'un titre, les recherche sur lrclib.net, une bibliothèque de paroles publique et gratuite.",
    ),
    "lrclibLyricsSetting": MessageLookupByLibrary.simpleMessage(
      "Trouver les paroles manquantes sur LRCLIB",
    ),
    "lyrics": MessageLookupByLibrary.simpleMessage("Paroles"),
    "lyricsAndQueue": MessageLookupByLibrary.simpleMessage(
      "Paroles et file d\'attente",
    ),
    "lyricsAndQueueBesidePlayerSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher les paroles et la file d\'attente à côté du lecteur",
    ),
    "lyricsBlur": MessageLookupByLibrary.simpleMessage(
      "Flou des autres lignes",
    ),
    "lyricsTextAlignment": MessageLookupByLibrary.simpleMessage(
      "Alignement des paroles",
    ),
    "lyricsTextSize": MessageLookupByLibrary.simpleMessage(
      "Taille des paroles",
    ),
    "madeForYou": MessageLookupByLibrary.simpleMessage("Pour vous"),
    "manualDlnaDevicesNote": MessageLookupByLibrary.simpleMessage(
      "Ajoute au sélecteur de diffusion une option pour ajouter un appareil DLNA par son adresse, pour les réseaux où les appareils ne sont pas détectés automatiquement, comme Tailscale ou un autre VPN.",
    ),
    "manualDlnaDevicesSetting": MessageLookupByLibrary.simpleMessage(
      "Autoriser l\'ajout d\'appareils DLNA par URL directe",
    ),
    "manualOfflineBanner": MessageLookupByLibrary.simpleMessage(
      "Vous êtes en mode hors ligne manuel",
    ),
    "medium": MessageLookupByLibrary.simpleMessage("Moyen"),
    "megabytesLabel": m87,
    "menu": MessageLookupByLibrary.simpleMessage("Menu"),
    "merryChristmasEve": MessageLookupByLibrary.simpleMessage(
      "Joyeux réveillon de Noël",
    ),
    "metadataProfile": MessageLookupByLibrary.simpleMessage(
      "Profil de métadonnées",
    ),
    "middle": MessageLookupByLibrary.simpleMessage("Centre"),
    "minimal": MessageLookupByLibrary.simpleMessage("Minimale"),
    "minimize": MessageLookupByLibrary.simpleMessage("Réduire"),
    "minute": MessageLookupByLibrary.simpleMessage("Minute"),
    "minutes": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesAbbreviated": m88,
    "minutesAgo": m89,
    "minutesCount": m90,
    "minutesShort": m91,
    "mix": MessageLookupByLibrary.simpleMessage("Mix"),
    "mixNoLongerAvailable": MessageLookupByLibrary.simpleMessage(
      "Ce mix n\'est plus disponible",
    ),
    "mixOrder": MessageLookupByLibrary.simpleMessage("Ordre du mix"),
    "monitor": MessageLookupByLibrary.simpleMessage("Surveiller"),
    "monitorArtist": MessageLookupByLibrary.simpleMessage(
      "Surveiller l\'artiste",
    ),
    "monitorArtistNote": m92,
    "monitorArtistSubtitle": MessageLookupByLibrary.simpleMessage(
      "Lidarr surveillera aussi les nouvelles sorties de l\'artiste",
    ),
    "monitorArtistUncheckNote": MessageLookupByLibrary.simpleMessage(
      "Décochez « Surveiller l\'artiste » pour n\'ajouter que cet album. Ce message ne s\'affiche qu\'une fois.",
    ),
    "monitorThisArtistNote": MessageLookupByLibrary.simpleMessage(
      "Surveiller l\'artiste indique à Lidarr de surveiller tous les albums de cet artiste, pas seulement celui-ci. Lidarr continuera aussi d\'ajouter les nouvelles sorties dès leur parution.",
    ),
    "moods": MessageLookupByLibrary.simpleMessage("Ambiances"),
    "moodsNote": MessageLookupByLibrary.simpleMessage(
      "Les ambiances sont les playlists AudioMuse-AI dont le nom se termine par _automatic. Elles apparaissent dès que votre serveur en contient au moins une.",
    ),
    "more": MessageLookupByLibrary.simpleMessage("Plus"),
    "moreFrom": m93,
    "moreOptions": MessageLookupByLibrary.simpleMessage("Plus d\'options"),
    "mosaic": MessageLookupByLibrary.simpleMessage("Mosaïque"),
    "mostPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Les plus écoutés des 30 derniers jours",
    ),
    "multiLibrarySelectionSetting": MessageLookupByLibrary.simpleMessage(
      "Autoriser la sélection de plusieurs bibliothèques",
    ),
    "multiUserSetting": MessageLookupByLibrary.simpleMessage(
      "Activer le mode multi-utilisateur",
    ),
    "music": MessageLookupByLibrary.simpleMessage("Musique"),
    "musicBrainzArtist": MessageLookupByLibrary.simpleMessage(
      "Artiste MusicBrainz",
    ),
    "musicBrainzRecording": MessageLookupByLibrary.simpleMessage(
      "Enregistrement MusicBrainz",
    ),
    "musicBrainzRelease": MessageLookupByLibrary.simpleMessage(
      "Sortie MusicBrainz",
    ),
    "musicBrainzReleaseGroup": MessageLookupByLibrary.simpleMessage(
      "Groupe de parutions MusicBrainz",
    ),
    "musicBrainzTrack": MessageLookupByLibrary.simpleMessage(
      "Piste MusicBrainz",
    ),
    "mute": MessageLookupByLibrary.simpleMessage("Couper le son"),
    "muted": MessageLookupByLibrary.simpleMessage("Muet"),
    "myNewPlaylist": MessageLookupByLibrary.simpleMessage(
      "Ma nouvelle playlist",
    ),
    "name": MessageLookupByLibrary.simpleMessage("Nom"),
    "nameAlreadyInLidarr": m94,
    "nameGroup": m95,
    "nameMix": m96,
    "nameRadio": m97,
    "nameWillBeRemovedFromDevice": m98,
    "namesMix": m99,
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "network": MessageLookupByLibrary.simpleMessage("Réseau"),
    "never": MessageLookupByLibrary.simpleMessage("Jamais"),
    "newDownloadsSavedTo": m100,
    "newPlaylist": MessageLookupByLibrary.simpleMessage("Nouvelle playlist"),
    "newSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "Nouvelle playlist intelligente",
    ),
    "newYearsEveGreeting": MessageLookupByLibrary.simpleMessage(
      "Bonjour, c\'est Alex, le développeur de JellyBox. Choisissez un bon titre pour minuit, et merci d\'avoir partagé cette année avec moi.",
    ),
    "newestFirst": MessageLookupByLibrary.simpleMessage(
      "Plus récents d\'abord",
    ),
    "newestRelease": MessageLookupByLibrary.simpleMessage("Dernière sortie"),
    "next": MessageLookupByLibrary.simpleMessage("Suivant"),
    "no": MessageLookupByLibrary.simpleMessage("Non"),
    "noAlbums": MessageLookupByLibrary.simpleMessage("Aucun album"),
    "noAlbumsFound": MessageLookupByLibrary.simpleMessage(
      "Aucun album trouvé.",
    ),
    "noAlbumsFoundInFiles": MessageLookupByLibrary.simpleMessage(
      "Aucun album trouvé dans ces fichiers.",
    ),
    "noAlbumsInThisGenre": MessageLookupByLibrary.simpleMessage(
      "Aucun album dans ce genre.",
    ),
    "noAlbumsInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Aucun album dans votre bibliothèque.",
    ),
    "noCastOrDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun appareil Cast ou DLNA trouvé sur ce réseau.",
    ),
    "noCompanionFound": MessageLookupByLibrary.simpleMessage(
      "Aucun companion trouvé sur votre réseau.",
    ),
    "noDlnaDeviceAnswered": m101,
    "noDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "Aucun appareil DLNA trouvé sur ce réseau.",
    ),
    "noDownloadedNamedYet": m102,
    "noDownloads": MessageLookupByLibrary.simpleMessage("Aucun téléchargement"),
    "noDownloadsYet": MessageLookupByLibrary.simpleMessage(
      "Aucun téléchargement pour l\'instant",
    ),
    "noFavouritesYet": MessageLookupByLibrary.simpleMessage(
      "Vous n\'avez encore rien ajouté aux favoris.",
    ),
    "noIcon": MessageLookupByLibrary.simpleMessage("Aucune icône"),
    "noLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "Aucune bibliothèque trouvée :(",
    ),
    "noLimit": MessageLookupByLibrary.simpleMessage("Sans limite"),
    "noLogYet": MessageLookupByLibrary.simpleMessage(
      "Aucun journal pour l\'instant",
    ),
    "noLyricsForThisTrack": MessageLookupByLibrary.simpleMessage(
      "Pas de paroles pour ce titre",
    ),
    "noMixAvailableFor": m103,
    "noMusicLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "Aucune bibliothèque musicale trouvée sur ce serveur",
    ),
    "noNamedForQuery": m104,
    "noOtherDevicesOnJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Aucun autre appareil n\'est connecté à Jellybox Link.",
    ),
    "noPlaylistsYet": MessageLookupByLibrary.simpleMessage(
      "Pas encore de playlists.",
    ),
    "noPreview": MessageLookupByLibrary.simpleMessage("Pas d\'aperçu"),
    "noResults": MessageLookupByLibrary.simpleMessage("Aucun résultat"),
    "noResultsFor": m105,
    "noServerAnsweredAtAddress": MessageLookupByLibrary.simpleMessage(
      "Aucun serveur Jellyfin, Emby ou Subsonic n\'a répondu à cette adresse.",
    ),
    "noSongs": MessageLookupByLibrary.simpleMessage("Aucun titre."),
    "noSongsDownloadedOnTheirOwn": MessageLookupByLibrary.simpleMessage(
      "Aucun titre téléchargé séparément pour l\'instant.",
    ),
    "noSongsFoundFor": m106,
    "noSongsInThisAlbum": MessageLookupByLibrary.simpleMessage(
      "Aucun titre dans cet album",
    ),
    "noSongsMatch": MessageLookupByLibrary.simpleMessage(
      "Aucun titre ne correspond.",
    ),
    "noSongsToShuffle": MessageLookupByLibrary.simpleMessage(
      "Aucun titre à lire en aléatoire",
    ),
    "noSongsYet": MessageLookupByLibrary.simpleMessage(
      "Aucun titre pour l\'instant.",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Aucune"),
    "normal": MessageLookupByLibrary.simpleMessage("Normale"),
    "notACompanionAddress": MessageLookupByLibrary.simpleMessage(
      "Cette adresse ne répond pas comme un JellyBox Companion.",
    ),
    "notAValidAddress": MessageLookupByLibrary.simpleMessage(
      "Cette adresse n\'est pas valide.",
    ),
    "notAvailableOffline": MessageLookupByLibrary.simpleMessage(
      "Indisponible hors ligne",
    ),
    "notFoundOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Introuvable sur MusicBrainz, tags issus des fichiers",
    ),
    "notInThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Pas dans cette playlist",
    ),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Absent de votre bibliothèque",
    ),
    "notLikedAnythingYet": MessageLookupByLibrary.simpleMessage(
      "Vous n\'avez encore rien aimé.",
    ),
    "notNow": MessageLookupByLibrary.simpleMessage("Pas maintenant"),
    "notReachableAt": m107,
    "nothingAnswersAt": m108,
    "nothingDownloadedYet": MessageLookupByLibrary.simpleMessage(
      "Rien de téléchargé pour l\'instant.",
    ),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Aucun résultat"),
    "nothingFoundDot": MessageLookupByLibrary.simpleMessage("Aucun résultat."),
    "nothingHereYet": MessageLookupByLibrary.simpleMessage(
      "Rien pour l\'instant.",
    ),
    "nothingHereYetShort": MessageLookupByLibrary.simpleMessage(
      "Rien pour l\'instant",
    ),
    "nothingInQueue": MessageLookupByLibrary.simpleMessage(
      "File d\'attente vide",
    ),
    "nothingIsPlaying": MessageLookupByLibrary.simpleMessage(
      "Aucune lecture en cours",
    ),
    "nothingPinnedHome": MessageLookupByLibrary.simpleMessage(
      "Rien d\'épinglé pour l\'instant. Choisissez « Épingler à l\'accueil » dans le menu d\'un album, d\'un artiste, d\'une playlist ou d\'un titre.",
    ),
    "nothingPinnedSidebar": MessageLookupByLibrary.simpleMessage(
      "Rien d\'épinglé pour l\'instant. Choisissez « Épingler à la barre latérale » dans le menu d\'un album, d\'un artiste, d\'une playlist ou d\'un titre.",
    ),
    "nothingPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Aucune écoute ces 30 derniers jours.",
    ),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage(
      "Aucune lecture en cours",
    ),
    "nothingSentYet": MessageLookupByLibrary.simpleMessage(
      "Rien n\'a encore été envoyé.",
    ),
    "nothingToAddFrom": m109,
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Rien à télécharger",
    ),
    "nothingToPlayFor": m110,
    "nothingToPlayIn": m111,
    "nothingToQueueIn": m112,
    "nothingToResumeIn": m113,
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "nowPlaying": MessageLookupByLibrary.simpleMessage("En cours de lecture"),
    "nowPlayingHaloSetting": MessageLookupByLibrary.simpleMessage(
      "Activer l\'effet de halo sur le média en cours de lecture",
    ),
    "off": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "offline": MessageLookupByLibrary.simpleMessage("Hors ligne"),
    "offlineAlbumNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne et cet album n\'est pas téléchargé.",
    ),
    "offlineFavouritesNotice": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne. Vos favoris reviendront dès que le serveur sera joignable.",
    ),
    "offlineGenreNotice": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne. Ce genre nécessite une connexion.",
    ),
    "offlineLibraryNotice": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne. Votre bibliothèque reviendra dès que le serveur sera joignable.",
    ),
    "offlineMode": MessageLookupByLibrary.simpleMessage("Mode hors ligne"),
    "offlineModeToggleNote": MessageLookupByLibrary.simpleMessage(
      "Ajoute sur la page d\'accueil un bouton qui arrête tout streaming, téléchargement et mise en cache. Seuls les titres téléchargés sont lus tant qu\'il est activé.",
    ),
    "offlineModeToggleSetting": MessageLookupByLibrary.simpleMessage(
      "Afficher le bouton du mode hors ligne",
    ),
    "offlineOnlyDownloads": MessageLookupByLibrary.simpleMessage(
      "Hors ligne — seuls les téléchargements sont disponibles",
    ),
    "offlinePlaylistNotLoaded": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne, cette playlist ne peut donc pas être chargée.",
    ),
    "offlinePlaylistsNotice": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne : les playlists nécessitent une connexion.",
    ),
    "offlineSearchNotice": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne : la recherche nécessite une connexion.",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("OK"),
    "oldestFirst": MessageLookupByLibrary.simpleMessage(
      "Plus anciens d\'abord",
    ),
    "onClose": MessageLookupByLibrary.simpleMessage("À la fermeture"),
    "onOpeningDownloadFrozenNote": m114,
    "onRepeat": MessageLookupByLibrary.simpleMessage("En boucle"),
    "onRepeatThisWeek": MessageLookupByLibrary.simpleMessage(
      "En boucle cette semaine",
    ),
    "onYourNetwork": MessageLookupByLibrary.simpleMessage("Sur votre réseau"),
    "oneLibraryMustStaySelected": MessageLookupByLibrary.simpleMessage(
      "Une bibliothèque doit rester sélectionnée.",
    ),
    "oneTabMustStayOn": MessageLookupByLibrary.simpleMessage(
      "Un onglet doit rester activé.",
    ),
    "online": MessageLookupByLibrary.simpleMessage("En ligne"),
    "onlyThisAlbumWillBeMonitored": MessageLookupByLibrary.simpleMessage(
      "Seul cet album sera surveillé",
    ),
    "open": MessageLookupByLibrary.simpleMessage("Ouvrir"),
    "openCompanionPage": MessageLookupByLibrary.simpleMessage(
      "Ouvrir la page du companion",
    ),
    "openDownloads": MessageLookupByLibrary.simpleMessage(
      "Ouvrir les téléchargements",
    ),
    "openJellyboxToConnect": MessageLookupByLibrary.simpleMessage(
      "Ouvrez JellyBox pour vous connecter à votre serveur",
    ),
    "openLastFm": MessageLookupByLibrary.simpleMessage("Ouvrir last.fm"),
    "openLastFmAgain": MessageLookupByLibrary.simpleMessage("Rouvrir last.fm"),
    "openLastFmFirst": MessageLookupByLibrary.simpleMessage(
      "Ouvrez d\'abord Last.fm pour autoriser l\'accès",
    ),
    "openOnIphoneToStart": MessageLookupByLibrary.simpleMessage(
      "Ouvrez JellyBox sur votre iPhone pour commencer",
    ),
    "openSettings": MessageLookupByLibrary.simpleMessage("Ouvrir les réglages"),
    "orUseAccountOnThisTv": MessageLookupByLibrary.simpleMessage(
      "Ou utilisez un compte déjà présent sur ce téléviseur :",
    ),
    "original": MessageLookupByLibrary.simpleMessage("Originale"),
    "originalOrder": MessageLookupByLibrary.simpleMessage("Ordre d\'origine"),
    "other": MessageLookupByLibrary.simpleMessage("Autres"),
    "pair": MessageLookupByLibrary.simpleMessage("Associer"),
    "pairCompanionFirst": MessageLookupByLibrary.simpleMessage(
      "Associez d\'abord le companion dans Paramètres > Intégrations.",
    ),
    "pairWithCompanion": MessageLookupByLibrary.simpleMessage(
      "Associer au companion",
    ),
    "pairedWith": m115,
    "pairedWithNamed": m116,
    "panelTranslucentSetting": MessageLookupByLibrary.simpleMessage(
      "Rendre les panneaux semi-transparents",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Mot de passe"),
    "pasteListenBrainzToken": MessageLookupByLibrary.simpleMessage(
      "Collez le jeton utilisateur figurant dans vos paramètres ListenBrainz.",
    ),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "perAlbum": MessageLookupByLibrary.simpleMessage("Par album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Par titre"),
    "periodDays": MessageLookupByLibrary.simpleMessage("jours"),
    "periodMonths": MessageLookupByLibrary.simpleMessage("mois"),
    "periodWeeks": MessageLookupByLibrary.simpleMessage("semaines"),
    "personalKey": MessageLookupByLibrary.simpleMessage("Clé personnelle"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage(
      "Choisissez vos couleurs",
    ),
    "pin": MessageLookupByLibrary.simpleMessage("Épingler"),
    "pinToHome": MessageLookupByLibrary.simpleMessage("Épingler à l\'accueil"),
    "pinToSidebar": MessageLookupByLibrary.simpleMessage(
      "Épingler à la barre latérale",
    ),
    "pinToStart": MessageLookupByLibrary.simpleMessage("Épingler à l\'accueil"),
    "pinned": MessageLookupByLibrary.simpleMessage("Épinglés"),
    "pinnedOn": m117,
    "pins": MessageLookupByLibrary.simpleMessage("Épingles"),
    "pinsLongevity": MessageLookupByLibrary.simpleMessage("Durée des épingles"),
    "pinsLongevityNote": MessageLookupByLibrary.simpleMessage(
      "Les épingles expirent automatiquement pour que l\'accueil reste toujours à jour.",
    ),
    "play": MessageLookupByLibrary.simpleMessage("Lire"),
    "playAlbum": MessageLookupByLibrary.simpleMessage("Lire l\'album"),
    "playAll": MessageLookupByLibrary.simpleMessage("Tout lire"),
    "playArtist": MessageLookupByLibrary.simpleMessage("Lire l\'artiste"),
    "playCount": MessageLookupByLibrary.simpleMessage("Nombre d\'écoutes"),
    "playDisc": MessageLookupByLibrary.simpleMessage("Lire le disque"),
    "playGenre": MessageLookupByLibrary.simpleMessage("Lire le genre"),
    "playMix": MessageLookupByLibrary.simpleMessage("Lire le mix"),
    "playNext": MessageLookupByLibrary.simpleMessage("Lire ensuite"),
    "playOn": MessageLookupByLibrary.simpleMessage("Lire sur"),
    "playOnADevice": MessageLookupByLibrary.simpleMessage(
      "Lire sur un appareil",
    ),
    "playPlaylist": MessageLookupByLibrary.simpleMessage("Lire la playlist"),
    "playShuffle": MessageLookupByLibrary.simpleMessage("Lecture aléatoire"),
    "playback": MessageLookupByLibrary.simpleMessage("Lecture"),
    "playedTimesLast30Days": m118,
    "playedTimesThisWeek": m119,
    "player": MessageLookupByLibrary.simpleMessage("Lecteur"),
    "playerBar": MessageLookupByLibrary.simpleMessage("Barre du lecteur"),
    "playerSettingsSummaryDesktop": MessageLookupByLibrary.simpleMessage(
      "Mode Studio et paroles",
    ),
    "playerSettingsSummaryMobile": MessageLookupByLibrary.simpleMessage(
      "Lecteur en paysage et paroles",
    ),
    "playing": MessageLookupByLibrary.simpleMessage("En lecture"),
    "playingNext": MessageLookupByLibrary.simpleMessage("À suivre"),
    "playingOn": m120,
    "playingOnADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Lecture depuis un autre serveur",
    ),
    "playingOnChooseDevice": m121,
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistCover": MessageLookupByLibrary.simpleMessage(
      "Pochette de la playlist",
    ),
    "playlistName": MessageLookupByLibrary.simpleMessage("Nom de la playlist"),
    "playlistNoSongsYet": MessageLookupByLibrary.simpleMessage(
      "Cette playlist ne contient encore aucun titre.",
    ),
    "playlistOrder": MessageLookupByLibrary.simpleMessage(
      "Ordre de la playlist",
    ),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playlistsCount": m122,
    "playsInJellybox": MessageLookupByLibrary.simpleMessage(
      "Écoutes dans JellyBox",
    ),
    "playsOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "Écoutes sur cet appareil",
    ),
    "pluginOutOfDateNotice": MessageLookupByLibrary.simpleMessage(
      "Le plugin JellyBox Relay de ce serveur n\'est pas à jour. Un administrateur du serveur peut le mettre à jour dans Dashboard → Plugins.",
    ),
    "popular": MessageLookupByLibrary.simpleMessage("Populaires"),
    "possibleMusicBrainzMatch": MessageLookupByLibrary.simpleMessage(
      "Correspondance MusicBrainz possible, vérifiez-la sur la page du companion",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Extrait"),
    "previous": MessageLookupByLibrary.simpleMessage("Précédent"),
    "privacy": MessageLookupByLibrary.simpleMessage("Confidentialité"),
    "profiles": MessageLookupByLibrary.simpleMessage("Profils"),
    "progressBarInfrequent": MessageLookupByLibrary.simpleMessage("Rare (2/s)"),
    "progressBarLive": MessageLookupByLibrary.simpleMessage("En continu"),
    "progressBarMedium": MessageLookupByLibrary.simpleMessage("Moyenne (4/s)"),
    "progressBarUpdateFrequency": MessageLookupByLibrary.simpleMessage(
      "Fréquence de mise à jour de la barre de progression",
    ),
    "progressBarUpdateFrequencyNote": MessageLookupByLibrary.simpleMessage(
      "Sur les ordinateurs moins puissants, une mise à jour moins fréquente peut réduire l\'utilisation des ressources pendant la lecture.",
    ),
    "projectApiKey": MessageLookupByLibrary.simpleMessage("Clé API du projet"),
    "qualityProfile": MessageLookupByLibrary.simpleMessage("Profil de qualité"),
    "queue": MessageLookupByLibrary.simpleMessage("File d\'attente"),
    "queueCache": MessageLookupByLibrary.simpleMessage(
      "Cache de la file d\'attente",
    ),
    "queueIsEmpty": MessageLookupByLibrary.simpleMessage(
      "La file d\'attente est vide",
    ),
    "quickConnectCodeHint": MessageLookupByLibrary.simpleMessage(
      "Vous recevrez un code à valider dans une application où vous êtes déjà connecté à ce serveur.",
    ),
    "quickConnectExpired": MessageLookupByLibrary.simpleMessage(
      "Le code Quick Connect a expiré. Réessayez.",
    ),
    "quickConnectInstructions": MessageLookupByLibrary.simpleMessage(
      "Sur un appareil où vous êtes déjà connecté, ouvrez Quick Connect dans vos paramètres utilisateur et saisissez ce code.",
    ),
    "quickConnectUnavailable": MessageLookupByLibrary.simpleMessage(
      "Quick Connect n\'est pas disponible sur ce serveur.",
    ),
    "quitJellybox": MessageLookupByLibrary.simpleMessage("Quitter JellyBox"),
    "random": MessageLookupByLibrary.simpleMessage("Aléatoire"),
    "randomOrder": MessageLookupByLibrary.simpleMessage("Ordre aléatoire"),
    "rate": MessageLookupByLibrary.simpleMessage("Noter"),
    "rating": MessageLookupByLibrary.simpleMessage("Note"),
    "ratingOfAlbum": MessageLookupByLibrary.simpleMessage("de l\'album"),
    "ratingOfArtist": MessageLookupByLibrary.simpleMessage("de l\'artiste"),
    "ratingOfSong": MessageLookupByLibrary.simpleMessage("du titre"),
    "readLess": MessageLookupByLibrary.simpleMessage("Réduire"),
    "readMore": MessageLookupByLibrary.simpleMessage("Lire la suite"),
    "readMoreOnGitHub": MessageLookupByLibrary.simpleMessage(
      "En savoir plus sur GitHub",
    ),
    "readingLidarrSettings": MessageLookupByLibrary.simpleMessage(
      "Lecture des paramètres Lidarr…",
    ),
    "readingTheFiles": MessageLookupByLibrary.simpleMessage(
      "Lecture des fichiers…",
    ),
    "rebuildMixesDebug": MessageLookupByLibrary.simpleMessage(
      "Régénérer les mix (debug)",
    ),
    "recent": MessageLookupByLibrary.simpleMessage("Récents"),
    "recentReleases": MessageLookupByLibrary.simpleMessage("Sorties récentes"),
    "recentReleasesNote": MessageLookupByLibrary.simpleMessage(
      "Albums classés par année de sortie, pour que les nouveautés restent visibles quand des albums plus anciens sont ajoutés à la bibliothèque.",
    ),
    "recentReleasesTintedSetting": MessageLookupByLibrary.simpleMessage(
      "Colorer les cartes selon la pochette",
    ),
    "recentlyAdded": MessageLookupByLibrary.simpleMessage("Ajoutés récemment"),
    "recentlyPlayed": MessageLookupByLibrary.simpleMessage("Écoutés récemment"),
    "recentlyUpdated": MessageLookupByLibrary.simpleMessage(
      "Mis à jour récemment",
    ),
    "refreshDaily": MessageLookupByLibrary.simpleMessage("Tous les jours"),
    "refreshManually": MessageLookupByLibrary.simpleMessage("Manuellement"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Actualiser maintenant"),
    "refreshOnOpening": MessageLookupByLibrary.simpleMessage("À l\'ouverture"),
    "refreshWeekly": MessageLookupByLibrary.simpleMessage(
      "Toutes les semaines",
    ),
    "refreshing": MessageLookupByLibrary.simpleMessage("Actualisation…"),
    "relayNoPassword": MessageLookupByLibrary.simpleMessage(
      "L\'accès à distance nécessite un mot de passe pour votre utilisateur Jellyfin.",
    ),
    "relayNotAssigned": MessageLookupByLibrary.simpleMessage(
      "Votre utilisateur Jellyfin n\'a pas de place d\'accès à distance. Demandez-en une au propriétaire du serveur.",
    ),
    "relayNotSetUp": MessageLookupByLibrary.simpleMessage(
      "Aucune adresse d\'accès à distance pour ce serveur pour l\'instant.",
    ),
    "relayPlanFull": MessageLookupByLibrary.simpleMessage(
      "L\'abonnement Jellybox Cloud de ce serveur n\'a plus de place libre pour votre utilisateur. Demandez au propriétaire d\'en libérer une.",
    ),
    "releaseDate": MessageLookupByLibrary.simpleMessage("Date de sortie"),
    "releaseNotes": MessageLookupByLibrary.simpleMessage("Notes de version"),
    "releaseTypeCompilation": MessageLookupByLibrary.simpleMessage(
      "Compilation",
    ),
    "releaseTypeSingle": MessageLookupByLibrary.simpleMessage("Single"),
    "released": MessageLookupByLibrary.simpleMessage("Sortie"),
    "rememberLyricsMode": MessageLookupByLibrary.simpleMessage(
      "Mémoriser le mode paroles",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Distante"),
    "remoteAccessNotWorking": MessageLookupByLibrary.simpleMessage(
      "L\'accès à distance ne fonctionne pas pour le moment. Le serveur est peut-être éteint, ou l\'accès à distance a été désactivé pour vous. Le propriétaire du serveur peut en voir la raison dans Jellyfin, sous Dashboard → Plugins → JellyBox Remote Access.",
    ),
    "remoteAddress": MessageLookupByLibrary.simpleMessage("Adresse distante"),
    "remoteAddressDescription": MessageLookupByLibrary.simpleMessage(
      "Une seconde adresse pour le même serveur, comme une URL Tailscale, WireGuard ou de reverse proxy. Jellybox utilise l\'adresse locale quand elle répond et bascule sur celle-ci dans le cas contraire.",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Retirer"),
    "removeDevice": MessageLookupByLibrary.simpleMessage("Retirer l\'appareil"),
    "removeDownload": MessageLookupByLibrary.simpleMessage(
      "Supprimer le téléchargement",
    ),
    "removeDownloadNotUpdated": MessageLookupByLibrary.simpleMessage(
      "Supprimer le téléchargement (il n\'est pas mis à jour)",
    ),
    "removeDownloadsFirst": MessageLookupByLibrary.simpleMessage(
      "Supprimez d\'abord vos téléchargements",
    ),
    "removeDownloadsFirstBody": m123,
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Retirer des favoris",
    ),
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Retirer de la playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Retirer de la file d\'attente",
    ),
    "removeGroup": MessageLookupByLibrary.simpleMessage("Supprimer le groupe"),
    "removeKeys": MessageLookupByLibrary.simpleMessage("Supprimer les clés"),
    "removeMix": MessageLookupByLibrary.simpleMessage("Supprimer le mix"),
    "removeNamed": m124,
    "removeProfileMessage": MessageLookupByLibrary.simpleMessage(
      "Ses serveurs seront déconnectés de cet appareil et ses téléchargements supprimés.",
    ),
    "removeProfileQuestion": m125,
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Supprimer l\'adresse distante",
    ),
    "removeRule": MessageLookupByLibrary.simpleMessage("Supprimer la règle"),
    "removedFromDownloads": m126,
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Élément retiré de la playlist",
    ),
    "removedName": m127,
    "renameThisDevice": MessageLookupByLibrary.simpleMessage(
      "Renommer cet appareil",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Répéter"),
    "repeatAll": MessageLookupByLibrary.simpleMessage("Tout répéter"),
    "repeatOne": MessageLookupByLibrary.simpleMessage("Répéter le titre"),
    "replace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "restartJellyboxToApply": MessageLookupByLibrary.simpleMessage(
      "Redémarrez JellyBox pour appliquer la modification",
    ),
    "resume": MessageLookupByLibrary.simpleMessage("Reprendre"),
    "resumeAtSong": m128,
    "resync": MessageLookupByLibrary.simpleMessage("Resynchroniser"),
    "retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "reverseOrder": MessageLookupByLibrary.simpleMessage("Inverser l\'ordre"),
    "right": MessageLookupByLibrary.simpleMessage("Droite"),
    "rightSide": MessageLookupByLibrary.simpleMessage("Côté droit"),
    "rockskyApiKeyIntro": MessageLookupByLibrary.simpleMessage(
      "Créez une clé API sur rocksky.app, dans API Applications, et collez-la ici.",
    ),
    "rootFolder": MessageLookupByLibrary.simpleMessage("Dossier racine"),
    "rows": MessageLookupByLibrary.simpleMessage("Lignes"),
    "ruleBeforeTheLast": MessageLookupByLibrary.simpleMessage("il y a plus de"),
    "ruleBetween": MessageLookupByLibrary.simpleMessage("entre"),
    "ruleContains": MessageLookupByLibrary.simpleMessage("contient"),
    "ruleDoesNotContain": MessageLookupByLibrary.simpleMessage(
      "ne contient pas",
    ),
    "ruleEver": MessageLookupByLibrary.simpleMessage("déjà"),
    "ruleInTheLast": MessageLookupByLibrary.simpleMessage("il y a moins de"),
    "ruleIs": MessageLookupByLibrary.simpleMessage("est"),
    "ruleIsEmpty": MessageLookupByLibrary.simpleMessage("est vide"),
    "ruleIsIn": MessageLookupByLibrary.simpleMessage("est dans"),
    "ruleIsLiked": MessageLookupByLibrary.simpleMessage("est aimé"),
    "ruleIsNot": MessageLookupByLibrary.simpleMessage("n\'est pas"),
    "ruleIsNotIn": MessageLookupByLibrary.simpleMessage("n\'est pas dans"),
    "ruleIsNotLiked": MessageLookupByLibrary.simpleMessage("n\'est pas aimé"),
    "ruleIsSet": MessageLookupByLibrary.simpleMessage("est défini"),
    "ruleLessThan": MessageLookupByLibrary.simpleMessage("inférieur à"),
    "ruleLongerThan": MessageLookupByLibrary.simpleMessage("plus long que"),
    "ruleMoreThan": MessageLookupByLibrary.simpleMessage("plus de"),
    "ruleNever": MessageLookupByLibrary.simpleMessage("jamais"),
    "ruleNo": MessageLookupByLibrary.simpleMessage("non"),
    "ruleNotInTheLast": MessageLookupByLibrary.simpleMessage(
      "pas dans les derniers",
    ),
    "ruleShorterThan": MessageLookupByLibrary.simpleMessage("plus court que"),
    "ruleYes": MessageLookupByLibrary.simpleMessage("oui"),
    "rules": MessageLookupByLibrary.simpleMessage("Règles"),
    "save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage(
      "Enregistrer comme playlist",
    ),
    "saveAsPlaylistNote": MessageLookupByLibrary.simpleMessage(
      "Enregistre les titres actuels comme playlist normale sur votre serveur. Elle ne change pas quand cette playlist intelligente est mise à jour.",
    ),
    "saveLyricsState": MessageLookupByLibrary.simpleMessage(
      "Mémoriser l\'affichage des paroles",
    ),
    "savedNameToServer": m129,
    "saving": MessageLookupByLibrary.simpleMessage("Enregistrement…"),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Rechercher à nouveau"),
    "sdCard": MessageLookupByLibrary.simpleMessage("Carte SD"),
    "sdCardMissing": MessageLookupByLibrary.simpleMessage("Carte SD (absente)"),
    "search": MessageLookupByLibrary.simpleMessage("Rechercher"),
    "searchAgain": MessageLookupByLibrary.simpleMessage(
      "Relancer la recherche",
    ),
    "searchFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la recherche",
    ),
    "searchFailedTryAgain": MessageLookupByLibrary.simpleMessage(
      "La recherche a échoué. Réessayez.",
    ),
    "searchHintArtistsAlbumsSongs": MessageLookupByLibrary.simpleMessage(
      "Artistes, albums, titres",
    ),
    "searching": MessageLookupByLibrary.simpleMessage("Recherche…"),
    "seasonalEffectsSetting": MessageLookupByLibrary.simpleMessage(
      "Touches festives (neige, bonnet de père Noël, bonhomme de neige, vœux)",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("Tout voir"),
    "seeAllCount": m130,
    "seeLess": MessageLookupByLibrary.simpleMessage("Voir moins"),
    "seeMore": MessageLookupByLibrary.simpleMessage("Voir plus"),
    "selectAPlaylist": MessageLookupByLibrary.simpleMessage(
      "Choisir une playlist",
    ),
    "selectLibrary": MessageLookupByLibrary.simpleMessage(
      "Choisir une bibliothèque",
    ),
    "selfSignedCertificate": m131,
    "sendAppLog": MessageLookupByLibrary.simpleMessage(
      "Envoyer le journal de l\'app",
    ),
    "sendFiles": MessageLookupByLibrary.simpleMessage("Envoyer des fichiers…"),
    "sendMusic": MessageLookupByLibrary.simpleMessage("Envoyer de la musique…"),
    "separatePage": MessageLookupByLibrary.simpleMessage("Page séparée"),
    "server": MessageLookupByLibrary.simpleMessage("Serveur"),
    "serverAddress": MessageLookupByLibrary.simpleMessage("Adresse du serveur"),
    "serverAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "Ce serveur est déjà ajouté.",
    ),
    "serverNamed": m132,
    "serverNotAccessible": MessageLookupByLibrary.simpleMessage(
      "Le serveur est inaccessible. Vérifiez l\'URL du serveur et votre connexion.",
    ),
    "serverSpeaksMultipleApis": MessageLookupByLibrary.simpleMessage(
      "Ce serveur prend en charge plusieurs API",
    ),
    "serverUrl": MessageLookupByLibrary.simpleMessage("URL du serveur"),
    "serverUrlAndApiKeyRequired": MessageLookupByLibrary.simpleMessage(
      "L\'URL du serveur et la clé API sont requises",
    ),
    "serverUrlAndLoginRequired": MessageLookupByLibrary.simpleMessage(
      "L\'URL du serveur et l\'identifiant sont requis",
    ),
    "serverUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "L\'URL du serveur n\'est pas valide. Essayez par exemple 192.168.1.10:8096 ou jellyfin.example.com",
    ),
    "serverUrlRequired": MessageLookupByLibrary.simpleMessage(
      "L\'URL du serveur est requise",
    ),
    "servers": MessageLookupByLibrary.simpleMessage("Serveurs"),
    "serversSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Comptes et adresses",
    ),
    "serviceRejectedSavedToken": m133,
    "serviceRejectedToken": m134,
    "setUp": MessageLookupByLibrary.simpleMessage("Configurer"),
    "setUpRelayPlugin": MessageLookupByLibrary.simpleMessage(
      "Configurer le plugin JellyBox Relay",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "shaderAdvection": MessageLookupByLibrary.simpleMessage("Advection"),
    "shaderClockFps": MessageLookupByLibrary.simpleMessage("FPS de l\'horloge"),
    "shaderCoverColors": MessageLookupByLibrary.simpleMessage(
      "Couleurs de la pochette dans l\'eau",
    ),
    "shaderDissipation": MessageLookupByLibrary.simpleMessage("Dissipation"),
    "shaderFlowMapSize": MessageLookupByLibrary.simpleMessage(
      "Taille de la carte de flux",
    ),
    "shaderReactToMouse": MessageLookupByLibrary.simpleMessage(
      "Réagir aux mouvements de la souris",
    ),
    "shaderStrength": MessageLookupByLibrary.simpleMessage("Intensité"),
    "shaderStrokeWidth": MessageLookupByLibrary.simpleMessage(
      "Largeur du tracé",
    ),
    "shaderVelocityGain": MessageLookupByLibrary.simpleMessage(
      "Gain de vitesse",
    ),
    "shaderVelocitySmoothing": MessageLookupByLibrary.simpleMessage(
      "Lissage de la vitesse",
    ),
    "shaderWaterColors": MessageLookupByLibrary.simpleMessage(
      "Couleurs de l\'eau",
    ),
    "shadow": MessageLookupByLibrary.simpleMessage("Ombre"),
    "share": MessageLookupByLibrary.simpleMessage("Partager"),
    "shareDeviceListWithDeveloper": MessageLookupByLibrary.simpleMessage(
      "Partager cette liste d\'appareils avec le développeur",
    ),
    "shareDevicesDialogBody": m135,
    "shareList": MessageLookupByLibrary.simpleMessage("Partager la liste"),
    "shareWhatJellyboxFound": MessageLookupByLibrary.simpleMessage(
      "Partager ce que JellyBox a trouvé ?",
    ),
    "sharedSecret": MessageLookupByLibrary.simpleMessage("Secret partagé"),
    "show": MessageLookupByLibrary.simpleMessage("Afficher"),
    "showAlbumsAs": MessageLookupByLibrary.simpleMessage(
      "Afficher les albums en",
    ),
    "showAllSongs": m136,
    "showAppLog": MessageLookupByLibrary.simpleMessage(
      "Afficher le journal de l\'app",
    ),
    "showHiddenLiveCovers": m137,
    "showInLandscapeMode": MessageLookupByLibrary.simpleMessage(
      "Afficher en mode paysage",
    ),
    "showJellybox": MessageLookupByLibrary.simpleMessage("Afficher JellyBox"),
    "showJellyboxTitle": MessageLookupByLibrary.simpleMessage(
      "Afficher le titre JellyBox",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Afficher moins"),
    "showLiveCover": MessageLookupByLibrary.simpleMessage(
      "Afficher la pochette animée",
    ),
    "showLyrics": MessageLookupByLibrary.simpleMessage("Afficher les paroles"),
    "showMiniPlayer": MessageLookupByLibrary.simpleMessage(
      "Afficher le mini-lecteur",
    ),
    "showMoodsUnderPlaylists": MessageLookupByLibrary.simpleMessage(
      "Afficher les ambiances dans la section Playlists",
    ),
    "showOnAlbumPage": MessageLookupByLibrary.simpleMessage(
      "Afficher sur la page de l\'album",
    ),
    "showOnPlayingNow": MessageLookupByLibrary.simpleMessage(
      "Afficher sur « En cours de lecture »",
    ),
    "showQualityBadges": MessageLookupByLibrary.simpleMessage(
      "Afficher les badges de qualité",
    ),
    "showQualityBadgesNote": MessageLookupByLibrary.simpleMessage(
      "Affiche des badges de qualité sur les lignes des titres. Notez que la qualité du fichier local est affichée si un fichier local est présent. Sinon, la qualité du fichier sur le serveur est utilisée.",
    ),
    "showRecentlyPlayedRow": MessageLookupByLibrary.simpleMessage(
      "Afficher la ligne « Écoutés récemment »",
    ),
    "showTheCode": MessageLookupByLibrary.simpleMessage("Afficher le code"),
    "shown": MessageLookupByLibrary.simpleMessage("Affiché"),
    "shuffle": MessageLookupByLibrary.simpleMessage("Aléatoire"),
    "shuffleOn": MessageLookupByLibrary.simpleMessage("Aléatoire activé"),
    "shufflePlay": MessageLookupByLibrary.simpleMessage("Lecture aléatoire"),
    "sidebarAndPlayer": MessageLookupByLibrary.simpleMessage(
      "Barre latérale et lecteur",
    ),
    "signIn": MessageLookupByLibrary.simpleMessage("Se connecter"),
    "signInAgain": MessageLookupByLibrary.simpleMessage("Se reconnecter"),
    "signInOnYourPhone": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous sur votre téléphone",
    ),
    "signInToStartListening": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous pour commencer l\'écoute",
    ),
    "signInToYourMusicServer": MessageLookupByLibrary.simpleMessage(
      "Connectez-vous à votre serveur de musique",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Se déconnecter"),
    "signedOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "Vous serez déconnecté de ce serveur.",
    ),
    "similarArtists": MessageLookupByLibrary.simpleMessage(
      "Artistes similaires",
    ),
    "singles": MessageLookupByLibrary.simpleMessage("Singles"),
    "skin": MessageLookupByLibrary.simpleMessage("Thème"),
    "skip": MessageLookupByLibrary.simpleMessage("Passer"),
    "skipped": MessageLookupByLibrary.simpleMessage("Ignoré"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage(
      "Minuterie de mise en veille",
    ),
    "sleepTimerAt": MessageLookupByLibrary.simpleMessage("à"),
    "sleepTimerOn": MessageLookupByLibrary.simpleMessage(
      "Minuterie de veille activée",
    ),
    "sleepTimerStopIn": MessageLookupByLibrary.simpleMessage("Arrêter dans"),
    "sleepTimerTracks": MessageLookupByLibrary.simpleMessage("titres"),
    "slow": MessageLookupByLibrary.simpleMessage("Lente"),
    "smallerLyrics": MessageLookupByLibrary.simpleMessage(
      "Paroles plus petites",
    ),
    "smartAddGroup": MessageLookupByLibrary.simpleMessage("Groupe"),
    "smartAddRule": MessageLookupByLibrary.simpleMessage("Règle"),
    "smartAddRuleToPreview": MessageLookupByLibrary.simpleMessage(
      "Ajoutez une règle pour voir les titres correspondants.",
    ),
    "smartAtLeastMatch": m138,
    "smartAtLeastMatchKept": m139,
    "smartAtMost": MessageLookupByLibrary.simpleMessage("Au plus"),
    "smartBetweenAnd": MessageLookupByLibrary.simpleMessage("et"),
    "smartFinishRulesToPreview": MessageLookupByLibrary.simpleMessage(
      "Complétez les règles en surbrillance pour voir un aperçu.",
    ),
    "smartLimit": MessageLookupByLibrary.simpleMessage("Limite"),
    "smartMatch": m140,
    "smartMatchAll": MessageLookupByLibrary.simpleMessage("toutes"),
    "smartMatchAny": MessageLookupByLibrary.simpleMessage("au moins une"),
    "smartMatchKept": m141,
    "smartMatchPrefix": MessageLookupByLibrary.simpleMessage("Respecter"),
    "smartMinutesUnit": MessageLookupByLibrary.simpleMessage("min"),
    "smartOfGroup": MessageLookupByLibrary.simpleMessage("de"),
    "smartOfTheseRules": MessageLookupByLibrary.simpleMessage("de ces règles"),
    "smartOrder": MessageLookupByLibrary.simpleMessage("Ordre"),
    "smartPlaylist": MessageLookupByLibrary.simpleMessage(
      "Playlist intelligente",
    ),
    "smartPlaylistCycle": MessageLookupByLibrary.simpleMessage(
      "Une playlist de ces règles utilise déjà celle-ci.",
    ),
    "smartPlaylistUpdates": m142,
    "smartPlaylists": MessageLookupByLibrary.simpleMessage(
      "Playlists intelligentes",
    ),
    "smartPresetForgottenFavourites": MessageLookupByLibrary.simpleMessage(
      "Favoris oubliés",
    ),
    "smartPresetMostPlayedThisMonth": MessageLookupByLibrary.simpleMessage(
      "Les plus écoutés ce mois-ci",
    ),
    "smartPresetNeverPlayed": MessageLookupByLibrary.simpleMessage(
      "Jamais écoutés",
    ),
    "smartPresetTopRated": MessageLookupByLibrary.simpleMessage(
      "Les mieux notés",
    ),
    "smartPreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de vérifier la bibliothèque. Réessayez plus tard.",
    ),
    "smartPreviewTruncatedNote": MessageLookupByLibrary.simpleMessage(
      "Ces règles couvrent une grande partie de la bibliothèque, seule une partie a donc été vérifiée. Ajoutez une règle de genre, d\'artiste ou de date pour la restreindre.",
    ),
    "smartRefreshSection": MessageLookupByLibrary.simpleMessage(
      "Actualisation",
    ),
    "smartRulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Certaines règles sont incomplètes.",
    ),
    "smartRulesTruncatedNote": MessageLookupByLibrary.simpleMessage(
      "Ces règles couvrent une grande partie de la bibliothèque, seule une partie a donc été vérifiée. Affinez-les dans « Modifier les règles ».",
    ),
    "smartSongsPerArtist": MessageLookupByLibrary.simpleMessage(
      "titres par artiste",
    ),
    "smartStartFrom": MessageLookupByLibrary.simpleMessage("Partir de"),
    "smartTimesInTheLast": MessageLookupByLibrary.simpleMessage(
      "fois dans les derniers",
    ),
    "someoneElse": MessageLookupByLibrary.simpleMessage("Quelqu\'un d\'autre"),
    "somethingAnswersNotCompanion": MessageLookupByLibrary.simpleMessage(
      "Quelque chose répond ici, mais ce n\'est pas un JellyBox Companion.",
    ),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Oups ! Un problème est survenu...",
    ),
    "song": MessageLookupByLibrary.simpleMessage("Titre"),
    "songWithArtist": m143,
    "songs": MessageLookupByLibrary.simpleMessage("Titres"),
    "songsCount": m144,
    "sort": MessageLookupByLibrary.simpleMessage("Trier"),
    "sortAToZ": MessageLookupByLibrary.simpleMessage("A à Z"),
    "sortBy": MessageLookupByLibrary.simpleMessage("Trier par"),
    "sortFirstToLast": MessageLookupByLibrary.simpleMessage(
      "Du premier au dernier",
    ),
    "sortLastToFirst": MessageLookupByLibrary.simpleMessage(
      "Du dernier au premier",
    ),
    "sortZToA": MessageLookupByLibrary.simpleMessage("Z à A"),
    "sortedByField": m145,
    "soundsLike": MessageLookupByLibrary.simpleMessage("Ressemble à"),
    "starsCount": m146,
    "startAlbumMix": MessageLookupByLibrary.simpleMessage(
      "Lancer un mix de l\'album",
    ),
    "startArtistMix": MessageLookupByLibrary.simpleMessage(
      "Lancer un mix de l\'artiste",
    ),
    "startGenreMix": MessageLookupByLibrary.simpleMessage(
      "Lancer un mix du genre",
    ),
    "startGenreRadio": MessageLookupByLibrary.simpleMessage(
      "Lancer la radio du genre",
    ),
    "startSongMix": MessageLookupByLibrary.simpleMessage(
      "Lancer un mix du titre",
    ),
    "starting": MessageLookupByLibrary.simpleMessage("Démarrage…"),
    "stopDownload": MessageLookupByLibrary.simpleMessage(
      "Arrêter le téléchargement",
    ),
    "stopPlaying": MessageLookupByLibrary.simpleMessage("Arrêter la lecture"),
    "stopPreview": MessageLookupByLibrary.simpleMessage("Arrêter l\'extrait"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Arrêter la minuterie"),
    "storage": MessageLookupByLibrary.simpleMessage("Stockage"),
    "storageFreeOfTotal": m147,
    "streamingQuality": MessageLookupByLibrary.simpleMessage(
      "Qualité du streaming",
    ),
    "streamingQualityLimitNote": MessageLookupByLibrary.simpleMessage(
      "Les titres au-dessus de la limite sont convertis par votre serveur. Les modifications s\'appliquent à partir du titre suivant.",
    ),
    "streamingQualityOnCellular": MessageLookupByLibrary.simpleMessage(
      "Qualité du streaming en données mobiles",
    ),
    "streamingQualityOnWifi": MessageLookupByLibrary.simpleMessage(
      "Qualité du streaming en Wi-Fi",
    ),
    "studioMode": MessageLookupByLibrary.simpleMessage("Mode Studio"),
    "studioModeFullscreenSetting": MessageLookupByLibrary.simpleMessage(
      "Passer le lecteur en plein écran quand le Mode Studio est activé",
    ),
    "studioModeKeepScreenOnNote": MessageLookupByLibrary.simpleMessage(
      "S\'applique tant que le Mode Studio est ouvert.",
    ),
    "studioModeTooltip": MessageLookupByLibrary.simpleMessage("Mode Studio"),
    "successfullyAddedToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Ajouté à la playlist",
    ),
    "successfullyDeletedAlbum": MessageLookupByLibrary.simpleMessage(
      "Album supprimé",
    ),
    "successfullyDeletedPlaylist": MessageLookupByLibrary.simpleMessage(
      "Playlist supprimée",
    ),
    "support": MessageLookupByLibrary.simpleMessage("Assistance"),
    "supportEmailSubject": MessageLookupByLibrary.simpleMessage(
      "Assistance JellyBox",
    ),
    "supportIntro": MessageLookupByLibrary.simpleMessage(
      "Des questions, des problèmes ou des idées ? Contactez-moi. Merci de donner le plus de détails possible - cela m\'aidera à identifier le problème et à vous aider à le résoudre.",
    ),
    "supportSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "E-mail, journal de l\'app, Discord, GitHub",
    ),
    "swipeOrTapAllForOtherResults": MessageLookupByLibrary.simpleMessage(
      "Balayez ou touchez « tout » pour voir les autres résultats.",
    ),
    "switchOn": MessageLookupByLibrary.simpleMessage("Activé"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Changer de profil"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Changer de serveur"),
    "switchUser": MessageLookupByLibrary.simpleMessage(
      "Changer d\'utilisateur",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("Synchronisation"),
    "syncEverythingAgain": MessageLookupByLibrary.simpleMessage(
      "Tout resynchroniser",
    ),
    "syncNow": MessageLookupByLibrary.simpleMessage("Synchroniser maintenant"),
    "synced": MessageLookupByLibrary.simpleMessage("Synchronisées"),
    "syncingEverythingAgain": MessageLookupByLibrary.simpleMessage(
      "Resynchronisation complète en cours. Cela peut prendre une minute.",
    ),
    "system": MessageLookupByLibrary.simpleMessage("Système"),
    "tapCodeToCopy": MessageLookupByLibrary.simpleMessage(
      "Touchez le code pour le copier",
    ),
    "tapToConnect": MessageLookupByLibrary.simpleMessage(
      "Touchez pour vous connecter",
    ),
    "telemetryNote": MessageLookupByLibrary.simpleMessage(
      "Jellybox compte les lancements de l\'app et envoie des rapports de plantage pour aider à corriger les bugs. Aucune donnée sur votre bibliothèque ou vos écoutes n\'est collectée.",
    ),
    "telemetryOptOutSetting": MessageLookupByLibrary.simpleMessage(
      "Désactiver les statistiques et les rapports de plantage",
    ),
    "theAudioDbAlbum": MessageLookupByLibrary.simpleMessage(
      "Album sur TheAudioDB",
    ),
    "theAudioDbArtist": MessageLookupByLibrary.simpleMessage(
      "Artiste sur TheAudioDB",
    ),
    "thirtySecondPreview": MessageLookupByLibrary.simpleMessage(
      "Aperçu de 30 secondes",
    ),
    "thisActionNeedsAConnection": MessageLookupByLibrary.simpleMessage(
      "Cette action nécessite une connexion",
    ),
    "thisArtist": MessageLookupByLibrary.simpleMessage("cet artiste"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("Cet appareil"),
    "thisTv": MessageLookupByLibrary.simpleMessage("Ce téléviseur"),
    "time": MessageLookupByLibrary.simpleMessage("Heure"),
    "title": MessageLookupByLibrary.simpleMessage("Titre"),
    "topResult": MessageLookupByLibrary.simpleMessage("Meilleur résultat"),
    "topTracks": MessageLookupByLibrary.simpleMessage("Titres populaires"),
    "trackArtists": MessageLookupByLibrary.simpleMessage("Artistes des titres"),
    "trackInfo": MessageLookupByLibrary.simpleMessage("Infos du titre"),
    "tracksCount": m148,
    "trust": MessageLookupByLibrary.simpleMessage("Faire confiance"),
    "trustFromNowOn": m149,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "tryFewerLetters": MessageLookupByLibrary.simpleMessage(
      "Essayez moins de lettres ou vérifiez l\'orthographe.",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelReady": MessageLookupByLibrary.simpleMessage(
      "L\'accès à distance est configuré et le tunnel est prêt.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Désactiver"),
    "tv": MessageLookupByLibrary.simpleMessage("TV"),
    "tvDeviceNameNote": m150,
    "tvFavouritesEmpty": MessageLookupByLibrary.simpleMessage(
      "Aimez des albums et des playlists pour les voir ici",
    ),
    "tvHoldToRemoveProfile": MessageLookupByLibrary.simpleMessage(
      "Maintenez OK sur un profil pour le retirer de ce téléviseur.",
    ),
    "tvLinkInstructions": MessageLookupByLibrary.simpleMessage(
      "Sur votre téléphone ou ordinateur, ouvrez Paramètres → Connexion, cliquez sur « Associer une TV » et saisissez ce code.",
    ),
    "tvLoginAccountHint": MessageLookupByLibrary.simpleMessage(
      "Saisissez vos identifiants avec la télécommande.",
    ),
    "tvLoginServerHint": MessageLookupByLibrary.simpleMessage(
      "Saisissez l\'adresse de votre serveur avec la télécommande, ou choisissez un serveur trouvé sur votre réseau.",
    ),
    "tvMode": MessageLookupByLibrary.simpleMessage("Mode TV"),
    "tvModeNote": MessageLookupByLibrary.simpleMessage(
      "« Auto » l\'active dans Plasma Bigscreen. Redémarrez JellyBox pour appliquer.",
    ),
    "tvNowConnected": m151,
    "tvQuickConnectHint": MessageLookupByLibrary.simpleMessage(
      "Quick Connect vous permet d\'approuver ce téléviseur depuis un téléphone ou un ordinateur sur lequel vous êtes déjà connecté, sans avoir à saisir de mot de passe avec la télécommande.",
    ),
    "typeCodeOnYourPhone": MessageLookupByLibrary.simpleMessage(
      "Saisissez un code sur votre téléphone",
    ),
    "typeToSearchLibrary": MessageLookupByLibrary.simpleMessage(
      "Saisissez pour rechercher dans votre bibliothèque.",
    ),
    "unavailableTrack": MessageLookupByLibrary.simpleMessage(
      "Titre indisponible",
    ),
    "unknownAlbum": MessageLookupByLibrary.simpleMessage("Album inconnu"),
    "unlike": MessageLookupByLibrary.simpleMessage("Je n\'aime plus"),
    "unmute": MessageLookupByLibrary.simpleMessage("Réactiver le son"),
    "unpair": MessageLookupByLibrary.simpleMessage("Dissocier"),
    "unpin": MessageLookupByLibrary.simpleMessage("Détacher"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage(
      "Désépingler de l\'accueil",
    ),
    "unpinFromSidebar": MessageLookupByLibrary.simpleMessage(
      "Désépingler de la barre latérale",
    ),
    "untrustedCertificate": MessageLookupByLibrary.simpleMessage(
      "Certificat non fiable",
    ),
    "unverifiableCertificate": m152,
    "upNext": MessageLookupByLibrary.simpleMessage("À suivre"),
    "upTo": MessageLookupByLibrary.simpleMessage("Jusqu\'à"),
    "updateAvailable": m153,
    "updatedJustNow": MessageLookupByLibrary.simpleMessage("à l\'instant"),
    "updatedWhen": m154,
    "updatedYesterday": MessageLookupByLibrary.simpleMessage("hier"),
    "uploadFailed": MessageLookupByLibrary.simpleMessage("Échec de l\'envoi."),
    "uploadingProgress": m155,
    "useOriginalCover": MessageLookupByLibrary.simpleMessage(
      "Utiliser l\'originale",
    ),
    "useOwnFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Utiliser vos propres clés fanart.tv",
    ),
    "useVideoCoversSetting": MessageLookupByLibrary.simpleMessage(
      "Utiliser les pochettes vidéo si disponibles",
    ),
    "userOnServer": m156,
    "userToken": MessageLookupByLibrary.simpleMessage("Jeton utilisateur"),
    "usingLinkWithPersonalKey": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link avec votre clé personnelle",
    ),
    "usingOwnProjectKey": MessageLookupByLibrary.simpleMessage(
      "Votre propre clé de projet",
    ),
    "versionBuildLabel": m157,
    "versionLabel": m158,
    "viewOn": MessageLookupByLibrary.simpleMessage("Voir sur"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Voir sur MusicBrainz",
    ),
    "viewOnSource": m159,
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeNormalization": MessageLookupByLibrary.simpleMessage(
      "Normalisation du volume",
    ),
    "volumeNormalizationNote": MessageLookupByLibrary.simpleMessage(
      "Baisse le volume des titres forts pour que tout soit joué à un niveau similaire. Utilise le volume sonore mesuré par votre serveur : Jellyfin 10.9 ou plus récent, ou les tags ReplayGain sur Navidrome. « Par album » conserve les écarts de volume au sein d\'un album. Sur cet appareil uniquement, pas lors de la diffusion.",
    ),
    "waitForDownloadsToFinish": MessageLookupByLibrary.simpleMessage(
      "Attendez d\'abord la fin des téléchargements en cours",
    ),
    "waiting": MessageLookupByLibrary.simpleMessage("En attente…"),
    "waitingForApproval": MessageLookupByLibrary.simpleMessage(
      "En attente d\'approbation",
    ),
    "wakingUp": MessageLookupByLibrary.simpleMessage("Réveil en cours…"),
    "whatLinkSees": MessageLookupByLibrary.simpleMessage("Ce que voit Link"),
    "whatsNew": MessageLookupByLibrary.simpleMessage("Nouveautés"),
    "whileCharging": MessageLookupByLibrary.simpleMessage("Pendant la charge"),
    "whoIsIt": MessageLookupByLibrary.simpleMessage("Qui êtes-vous ?"),
    "whosListening": MessageLookupByLibrary.simpleMessage("Qui écoute ?"),
    "wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "window": MessageLookupByLibrary.simpleMessage("Fenêtre"),
    "working": MessageLookupByLibrary.simpleMessage("En cours…"),
    "year": MessageLookupByLibrary.simpleMessage("Année"),
    "yes": MessageLookupByLibrary.simpleMessage("Oui"),
    "youAreOffline": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne.",
    ),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage(
      "Vous aimerez aussi",
    ),
    "yourDevice": MessageLookupByLibrary.simpleMessage("Votre appareil"),
    "yourFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Vos clés fanart.tv",
    ),
    "yourLikedSongs": MessageLookupByLibrary.simpleMessage("Vos titres likés"),
    "yourMostPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Vos titres les plus écoutés des 30 derniers jours",
    ),
    "youreOffline": MessageLookupByLibrary.simpleMessage(
      "Vous êtes hors ligne",
    ),
  };
}
