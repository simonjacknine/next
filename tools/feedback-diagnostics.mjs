// Shared by the feedback form and its submission handler. Only the private
// report should receive this result. Public issue bodies use their own fields.
const rules = new Map();

function allow(keys, pattern) {
    for (const key of keys.split(' ')) rules.set(key, pattern);
}

const version = /^v?\d+(?:\.\d+)*$/;
allow('addon client', version);
allow('build interface focusQuest', /^[1-9]\d{0,8}$/);
allow('flavor', /^(?:retail|era|tbc|mists|forever)$/);
allow('locale', /^(?:enUS|enGB|deDE|frFR|esES|esMX|itIT|ptBR|ruRU|koKR|zhCN|zhTW)$/);
allow('mode', /^(?:picker|quests|modules)$/);
allow('last.path', /^(?:empty|nameplate|keep|name|nameplateName)$/);
allow('last.result', /^(?:matched|missed)$/);
allow('scanError', /^(?:apiMissing|filterMissing|logPending)$/);
allow('combat last.combat masterAllModules myTargetsIntegration restedXPIntegration rareScannerIntegration itemTreeIntegration polestarIntegration followTheArrowIntegration guidelimeIntegration adventureGuideIntegration rareScannerZone showPickerArrow showTooltips hidden hotkeysOnly masterHidden watchedOnly trackerNearbyOnly', /^[01]$/);

const addons = ['QuestieDB', 'Questie', 'RXPGuides', 'Polestar', 'FollowTheArrow', 'Guidelime',
    'AdventureGuideForever', 'RareScanner', 'SilverDragon', 'ItemTree', 'EllesmereUIQuestTracker',
    'FlareUI', 'OneMoreQuest', 'DaylightUI_Quests', 'QuestonForever'];
for (const name of addons) {
    rules.set(name, /^(?:missing|available|active|incompatible)$/);
    rules.set(name + '.version', version);
}

export function decodeNextDiagnostics(input) {
    if (input == null || input === '') return null;
    if (typeof input !== 'string') throw new Error('Diagnostics must be text.');
    if (input.length > 4096) throw new Error('Diagnostics exceed the 4096-character limit.');
    if (!input.trim()) return null;

    const [format, ...fields] = input.trim().split('|');
    if (format !== 'NEXT1') throw new Error('Unsupported Next! diagnostics format.');
    const values = {};
    if (!fields.length) throw new Error('Diagnostics contain no fields.');
    for (const field of fields) {
        const pair = /^([A-Za-z._]+)=([A-Za-z0-9._]+)$/.exec(field);
        if (!pair || pair[0] !== field) throw new Error('Invalid diagnostic field.');
        const [, key, value] = pair;
        if (!rules.get(key)?.test(value) || value.length > 32 || Object.hasOwn(values, key)) {
            throw new Error('Invalid or repeated diagnostic field.');
        }
        values[key] = value;
    }
    return values;
}
