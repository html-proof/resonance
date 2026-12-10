/// Why every download control is disabled.
///
/// Downloads would need an explicit offline-storage grant from the server.
/// The Resonance API exposes no download endpoint or offline licence: its
/// playback sources are short-lived signed streaming URLs for the current
/// session only, and the GaanaPy catalogue grants no offline rights.
/// Protected streams are never captured or saved.
const downloadsDisabledReason =
    'Downloads are disabled: this Resonance server does not grant '
    'offline-storage rights for any song.';
