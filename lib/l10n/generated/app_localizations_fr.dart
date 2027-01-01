// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Salam';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get serverCheckTitle => 'Connexion au serveur';

  @override
  String get serverCheckConnected => 'Connecté';

  @override
  String get errorNetwork =>
      'Impossible de joindre le serveur. Vérifiez votre connexion internet, puis réessayez.';

  @override
  String get errorTimeout =>
      'Le serveur met trop de temps à répondre. Réessayez dans un instant.';

  @override
  String get errorServer =>
      'Le serveur rencontre un problème. Réessayez plus tard.';

  @override
  String get errorUnexpected => 'Une erreur s\'est produite. Réessayez.';

  @override
  String get stateLoading => 'Chargement…';

  @override
  String get statusSubmitted => 'Reçu';

  @override
  String get statusVerified => 'Vérifié';

  @override
  String get statusAssigned => 'Équipe désignée';

  @override
  String get statusInProgress => 'Intervention en cours';

  @override
  String get statusResolved => 'Travaux terminés, contrôle en cours';

  @override
  String get statusClosed => 'Résolu';

  @override
  String get statusRejected => 'Non retenu';

  @override
  String get statusUnknown => 'Statut inconnu';

  @override
  String stateOffline(String date) {
    return 'Vous êtes hors ligne. Contenu enregistré le $date.';
  }

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabMap => 'Carte';

  @override
  String get tabReports => 'Suivi';

  @override
  String get tabProfile => 'Profil';

  @override
  String get actionReport => 'Signaler';

  @override
  String get reportsTitle => 'Mes signalements';

  @override
  String get newReportTitle => 'Nouveau signalement';

  @override
  String get comingSoon => 'Bientôt disponible.';

  @override
  String get tagline => 'Des routes plus sûres. Ensemble.';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get actionSendReport => 'Envoyer le signalement';

  @override
  String get actionSaveDraft => 'Enregistrer le brouillon';

  @override
  String get actionContinue => 'Continuer';

  @override
  String get actionDeleteDraft => 'Supprimer le brouillon';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldCategoryHint => 'Choisir une catégorie';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldDescriptionHint => 'Décrivez le problème';

  @override
  String get errorRequired => 'Ce champ est obligatoire.';

  @override
  String get galleryTitle => 'Composants';

  @override
  String get galleryTextSize => 'Taille du texte';

  @override
  String get galleryLogo => 'Logo';

  @override
  String get galleryText => 'Texte';

  @override
  String get galleryButtons => 'Boutons';

  @override
  String get galleryFields => 'Champs';

  @override
  String get galleryStatuses => 'Statuts';

  @override
  String get galleryStates => 'États des pages';

  @override
  String get welcomeText =>
      'Signalez un danger sur la route avec une photo, puis suivez ce qui est fait.';

  @override
  String get phoneTitle => 'Votre numéro de téléphone';

  @override
  String get phoneText => 'Nous vous enverrons un code par SMS.';

  @override
  String get fieldPhone => 'Numéro de téléphone';

  @override
  String get actionSendCode => 'Envoyer le code';

  @override
  String get errorPhone => 'Saisissez les 8 chiffres d\'un numéro mauritanien.';

  @override
  String get errorTooManyRequests => 'Trop de tentatives. Réessayez plus tard.';

  @override
  String waitBeforeCode(String time) {
    return 'Attendez $time avant de demander un code.';
  }

  @override
  String get codeTitle => 'Saisissez le code';

  @override
  String codeText(String phone) {
    return 'Il a été envoyé par SMS au $phone.';
  }

  @override
  String get fieldCode => 'Code à 6 chiffres';

  @override
  String get actionSignIn => 'Se connecter';

  @override
  String get errorCode => 'Ce code est faux ou n\'est plus valable.';

  @override
  String get errorCodeLength => 'Saisissez les 6 chiffres du code.';

  @override
  String waitBeforeTry(String time) {
    return 'Attendez $time avant de réessayer.';
  }

  @override
  String get actionNewCode => 'Envoyer un nouveau code';

  @override
  String newCodeIn(String time) {
    return 'Nouveau code dans $time';
  }

  @override
  String get newCodeSent =>
      'Nous vous avons envoyé un nouveau code. L\'ancien ne marche plus.';

  @override
  String get errorCodeBlocked => 'Trop de codes faux. Demandez-en un nouveau.';

  @override
  String get sessionExpired =>
      'Votre session a expiré. Connectez-vous à nouveau.';

  @override
  String get nameTitle => 'Votre nom';

  @override
  String get nameText =>
      'Facultatif. Les personnes qui vérifient vos signalements peuvent le voir.';

  @override
  String get fieldName => 'Nom complet';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionSkip => 'Plus tard';

  @override
  String get unsupportedTitle => 'Compte non pris en charge';

  @override
  String unsupportedText(String phone) {
    return 'Cette application est réservée aux citoyens. Le numéro $phone a un compte professionnel.';
  }

  @override
  String get actionOtherNumber => 'Utiliser un autre numéro';

  @override
  String get profileNoName => 'Ajouter votre nom';

  @override
  String get actionSignOut => 'Se déconnecter';

  @override
  String get signOutTitle => 'Quitter ce compte ?';

  @override
  String get signOutText =>
      'Pour vous reconnecter, il vous faudra un nouveau code par SMS.';

  @override
  String get actionCancel => 'Annuler';

  @override
  String stepOf(int number, int count) {
    return 'Étape $number sur $count';
  }

  @override
  String get actionLeave => 'Fermer';

  @override
  String get captureTitle => 'Photo du problème';

  @override
  String captureText(int max) {
    return 'Prenez une photo nette, depuis un endroit sûr. Vous pouvez en ajouter jusqu\'à $max.';
  }

  @override
  String photoCount(int count, int max) {
    return 'Photos : $count sur $max';
  }

  @override
  String photoNumber(int number, int count) {
    return 'Photo $number sur $count';
  }

  @override
  String get actionTakePhoto => 'Prendre une photo';

  @override
  String get actionAddPhoto => 'Ajouter une photo';

  @override
  String get actionRetakePhoto => 'Reprendre la photo';

  @override
  String get actionRemovePhoto => 'Supprimer';

  @override
  String get errorCamera => 'L\'appareil photo n\'a pas pu s\'ouvrir.';

  @override
  String get errorPhoto => 'Cette photo est inutilisable. Reprenez-la.';

  @override
  String get errorReportChanged =>
      'Ce signalement vient de changer. Voici la liste à jour.';

  @override
  String get categoryTitle => 'Quel est le problème ?';

  @override
  String get groupRoad => 'Dégâts sur la route';

  @override
  String get groupOther => 'Autres problèmes';

  @override
  String get mapAuthors => '© Contributeurs d\'OpenStreetMap';

  @override
  String get locationTitle => 'Où est le problème ?';

  @override
  String get locationSearching => 'Recherche de votre position…';

  @override
  String locationFound(int meters) {
    return 'Votre position est connue à $meters m près. Si le problème n\'est pas sous l\'épingle, déplacez la carte.';
  }

  @override
  String locationInaccurate(int meters) {
    return 'Votre position n\'est connue qu\'à $meters m près. Déplacez la carte pour mettre l\'épingle sur le problème.';
  }

  @override
  String get locationChosen =>
      'L\'épingle montre l\'endroit que vous avez choisi.';

  @override
  String get locationOff =>
      'La localisation de votre téléphone est désactivée. Activez-la, ou déplacez la carte jusqu\'au problème.';

  @override
  String get locationRefused =>
      'L\'application n\'a pas accès à votre position. Autorisez-la, ou déplacez la carte jusqu\'au problème.';

  @override
  String get locationNotFound =>
      'Votre position n\'a pas été trouvée. Réessayez dehors, ou déplacez la carte jusqu\'au problème.';

  @override
  String get actionMyPosition => 'Ma position';

  @override
  String get actionOpenSettings => 'Ouvrir les réglages';

  @override
  String get actionAllow => 'Autoriser';

  @override
  String get actionConfirmPlace => 'Confirmer cet endroit';

  @override
  String get existingSearching => 'Recherche du même problème à proximité…';

  @override
  String get existingTitle => 'Est-ce déjà signalé ?';

  @override
  String get existingText =>
      'Un problème du même type a été signalé à proximité. Si c\'est celui-ci, confirmez-le : c\'est plus utile qu\'un second signalement.';

  @override
  String reportDistance(int meters, String date) {
    return 'À $meters m, signalé le $date';
  }

  @override
  String get reportNotVerified =>
      'Son texte et sa photo apparaîtront une fois le signalement vérifié.';

  @override
  String reportConfirmations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirmé par $count personnes',
      one: 'Confirmé par $count personne',
    );
    return '$_temp0';
  }

  @override
  String get reportIsMine => 'Vous avez envoyé ce signalement.';

  @override
  String get reportIsConfirmed => 'Vous l\'avez déjà confirmé.';

  @override
  String get reportPhoto => 'Photo du signalement';

  @override
  String get actionSameProblem => 'C\'est celui-ci';

  @override
  String get actionDifferent => 'Le mien est différent';

  @override
  String get actionDone => 'Terminé';

  @override
  String get actionUndo => 'Annuler ma confirmation';

  @override
  String get thanksTitle => 'Merci pour votre confirmation';

  @override
  String get thanksText =>
      'Votre confirmation aide à montrer l\'importance du problème. Votre photo n\'a pas été envoyée, et vous ne recevrez pas de nouvelles de ce signalement.';

  @override
  String get thanksAgainText =>
      'Vous aviez déjà confirmé ce signalement : rien de nouveau n\'a été envoyé.';

  @override
  String get thanksMineTitle => 'Vous l\'avez déjà signalé';

  @override
  String get thanksMineText =>
      'Votre premier signalement est toujours ouvert : rien de nouveau n\'a été envoyé.';

  @override
  String get errorUndo =>
      'Ce signalement a changé : votre confirmation ne peut plus être annulée.';

  @override
  String get submitTitle => 'Vérifier et envoyer';

  @override
  String get submitMap => 'Carte de l\'endroit choisi';

  @override
  String get fieldLandmark => 'Point de repère (facultatif)';

  @override
  String get fieldLandmarkHint => 'Près du marché, par exemple';

  @override
  String get fieldDanger => 'Des personnes sont en danger';

  @override
  String get fieldDangerHint =>
      'Le signalement est traité avec une priorité plus élevée.';

  @override
  String get submitVisibility =>
      'Une fois le signalement vérifié, les personnes à proximité peuvent voir la photo et la description.';

  @override
  String get sending => 'Envoi en cours…';

  @override
  String sendingPart(int percent) {
    return 'Envoi en cours… $percent %';
  }

  @override
  String get sendingCheck => 'Vérification des photos…';

  @override
  String get actionStop => 'Arrêter l\'envoi';

  @override
  String get errorPhotoRefused =>
      'Le serveur a refusé une photo. Reprenez-la, puis envoyez.';

  @override
  String get errorCategoryRefused =>
      'Cette catégorie n\'est plus disponible. Choisissez-en une autre.';

  @override
  String get errorPlaceRefused =>
      'Le serveur a refusé cet endroit. Déplacez l\'épingle, puis confirmez.';

  @override
  String get errorTextRefused =>
      'Le serveur a refusé la description ou le point de repère. Modifiez le texte, puis envoyez.';

  @override
  String get sendAgainIsSafe =>
      'Votre signalement est conservé, et il n\'est jamais envoyé deux fois.';

  @override
  String get receiptTitle => 'Signalement envoyé';

  @override
  String get receiptReference => 'Référence';

  @override
  String get receiptText => 'Merci. Un opérateur va le vérifier.';

  @override
  String get receiptGrouped =>
      'Merci. Le même problème avait déjà été signalé ici : les deux signalements sont maintenant traités ensemble. Le vôtre garde sa propre référence.';

  @override
  String get receiptAlready =>
      'Il était déjà arrivé au premier essai. Les modifications faites ensuite n\'ont pas été ajoutées.';

  @override
  String get leaveTitle => 'Le terminer plus tard ?';

  @override
  String get leaveText =>
      'Ce signalement n\'a pas été envoyé. Enregistrez-le comme brouillon pour le terminer plus tard, ou supprimez-le avec ses photos.';

  @override
  String get mapLabel =>
      'Carte. Déplacez-la pour changer l\'endroit sous l\'épingle.';

  @override
  String get mapMissing =>
      'La carte ne peut pas s\'afficher. Vérifiez votre connexion Internet.';

  @override
  String get mapMissingSmall =>
      'La carte ne peut pas s\'afficher, mais l\'endroit est enregistré.';

  @override
  String locationWithoutMap(Object meters) {
    return 'Votre position sera envoyée comme lieu du problème, à $meters m près. Placez-vous à côté, et ajoutez un point de repère à la dernière étape.';
  }

  @override
  String get locationKept => 'L\'endroit que vous aviez choisi est conservé.';

  @override
  String get locationMissing =>
      'Sans la carte, l\'endroit ne peut pas être choisi à la main. Utilisez votre position, ou affichez à nouveau la carte.';

  @override
  String get locationOffNoMap =>
      'La localisation de votre téléphone est désactivée. Activez-la pour indiquer le lieu du problème.';

  @override
  String get locationRefusedNoMap =>
      'L\'application n\'a pas accès à votre position. Autorisez-la pour indiquer le lieu du problème.';

  @override
  String get locationNotFoundNoMap =>
      'Votre position n\'a pas été trouvée. Allez dehors, puis réessayez.';

  @override
  String get reportGrouped => 'Regroupé avec un autre signalement';

  @override
  String get reportsActive => 'En cours';

  @override
  String get reportsFinished => 'Terminés';

  @override
  String get reportsNoneActive => 'Vous n\'avez aucun signalement en cours.';

  @override
  String get reportsNoneFinished =>
      'Aucun signalement n\'est terminé pour le moment.';

  @override
  String get actionNewReport => 'Signaler un problème';

  @override
  String get reportsMayBeOld => 'Ces signalements ont peut-être changé depuis.';

  @override
  String get reportTitle => 'Signalement';

  @override
  String get reportNotFound => 'Ce signalement est introuvable.';

  @override
  String get reportMayBeOld => 'Ce signalement a peut-être changé depuis.';

  @override
  String get reportLandmark => 'Point de repère';

  @override
  String get reportSentOn => 'Envoyé le';

  @override
  String get reportPhotosBefore => 'Photos du problème';

  @override
  String get reportPhotosAfter => 'Photos des travaux';

  @override
  String get photoMissing => 'Cette photo ne peut pas s\'afficher.';

  @override
  String get reportTimeline => 'Suivi';

  @override
  String get eventCreated => 'Vous avez envoyé le signalement.';

  @override
  String get eventVerified => 'Un opérateur l\'a vérifié.';

  @override
  String get eventRejected => 'Il n\'a pas été retenu.';

  @override
  String get eventAssigned => 'Une équipe a été désignée.';

  @override
  String get eventStarted => 'Les travaux ont commencé.';

  @override
  String get eventResolved => 'L\'équipe a terminé. Son travail est contrôlé.';

  @override
  String get eventClosed => 'Le problème est résolu.';

  @override
  String get eventGrouped =>
      'Il a été regroupé avec un autre signalement du même problème.';

  @override
  String get eventUnknown => 'Le signalement a été mis à jour.';

  @override
  String eventReason(Object reason) {
    return 'Motif : $reason';
  }

  @override
  String get reportSentBack =>
      'Les travaux n\'étaient pas terminés. L\'équipe y travaille de nouveau.';

  @override
  String get reportGroupedText =>
      'Quelqu\'un d\'autre a signalé le même problème : les deux signalements sont traités ensemble. Le statut et les photos des travaux sont les mêmes pour les deux.';

  @override
  String get actionFollowReport => 'Suivre ce signalement';

  @override
  String get homeNearby => 'Signalés près de vous';

  @override
  String get homeLocationOff =>
      'La localisation de votre téléphone est désactivée. Activez-la pour voir les signalements près de vous.';

  @override
  String get homeLocationRefused =>
      'Autorisez l\'accès à votre position pour voir les signalements près de vous.';

  @override
  String get homeLocationNotFound =>
      'Votre position est introuvable. Réessayez à l\'extérieur.';

  @override
  String get nearbyNone => 'Aucun signalement ouvert à moins de 5 km.';

  @override
  String nearbyFull(Object count) {
    return 'Seuls les $count signalements les plus proches sont affichés.';
  }

  @override
  String get homeLatest => 'Votre dernier signalement';

  @override
  String get mapReportsLabel => 'Carte des signalements ouverts';

  @override
  String get mapSearching => 'Recherche des signalements…';

  @override
  String mapCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count signalements ouverts ici',
      one: '1 signalement ouvert ici',
      zero: 'Aucun signalement ouvert ici.',
    );
    return '$_temp0';
  }

  @override
  String get actionSearchArea => 'Chercher ici';

  @override
  String mapFull(Object count) {
    return 'Seuls les $count plus proches du centre sont affichés. Zoomez pour voir les autres.';
  }

  @override
  String get mapTooWide =>
      'Seuls les signalements à moins de 5 km du centre sont affichés.';

  @override
  String get filterStatus => 'Statut';

  @override
  String get filterAll => 'Tous';

  @override
  String get actionConfirm => 'Je le vois aussi';

  @override
  String get confirmText =>
      'Voyez-vous le même problème ? Votre confirmation montre son importance. Vous ne recevrez pas de nouvelles de ce signalement.';

  @override
  String get errorConfirm =>
      'Ce signalement a changé : il ne peut plus être confirmé.';

  @override
  String get mapLocationOff =>
      'La localisation de votre téléphone est désactivée : la carte montre Nouakchott. Activez-la, ou déplacez la carte.';

  @override
  String get mapLocationRefused =>
      'L\'application n\'a pas accès à votre position : la carte montre Nouakchott. Autorisez-la, ou déplacez la carte.';

  @override
  String get mapLocationNotFound =>
      'Votre position est introuvable. Réessayez à l\'extérieur, ou déplacez la carte.';

  @override
  String get actionShowList => 'Afficher en liste';

  @override
  String get actionShowMap => 'Afficher la carte';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications: $count non lues',
      one: 'Notifications: 1 non lue',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAll => 'Toutes';

  @override
  String get notificationsNew => 'Non lues';

  @override
  String get notificationsNone =>
      'Aucune nouvelle pour l\'instant. Vous verrez ici l\'avancement de vos signalements.';

  @override
  String get notificationsNoneNew => 'Vous avez tout lu.';

  @override
  String get actionReadAll => 'Tout marquer comme lu';

  @override
  String get notificationUnread => 'Non lue';

  @override
  String get listMayBeOld => 'Cette liste a pu changer depuis.';

  @override
  String get homeNews => 'Dernières nouvelles';

  @override
  String get draftsTitle => 'Brouillons';

  @override
  String get draftsNone =>
      'Rien n\'attend ici. Un signalement enregistré pour plus tard reste sur ce téléphone.';

  @override
  String get draftsUnsent => 'Pas encore envoyés';

  @override
  String get draftUntitled => 'Nouveau signalement';

  @override
  String get draftUnfinished => 'À terminer';

  @override
  String get draftQueued => 'En attente d\'envoi';

  @override
  String get draftAttention => 'À corriger';

  @override
  String get draftText =>
      'Ce signalement est seulement sur ce téléphone. Le supprimer supprime aussi ses photos.';

  @override
  String get existingOffline =>
      'Sans internet, enregistrez ce signalement et terminez-le plus tard. Tout ce que vous avez saisi est gardé.';

  @override
  String get queuedTitle => 'Enregistré, pas encore envoyé';

  @override
  String get queuedText =>
      'Le serveur est injoignable. Salam enverra ce signalement dès que possible, tant que l\'application est ouverte. Vous le trouverez dans Suivi, sous Brouillons.';

  @override
  String queueSent(String reference) {
    return 'Le signalement $reference a été envoyé.';
  }

  @override
  String get draftSending => 'Envoi en cours';

  @override
  String get actionSendNow => 'Envoyer maintenant';

  @override
  String get offlineStrip =>
      'Pas d\'internet. Vos signalements restent sur ce téléphone.';

  @override
  String signOutDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count signalements non envoyés seront supprimés de ce téléphone.',
      one: '1 signalement non envoyé sera supprimé de ce téléphone.',
    );
    return '$_temp0';
  }
}
