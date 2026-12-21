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
allow('locale', /^(?:enUS|enGB|deDE|frFR|esES|esMX|itIT|ptBR|ruRU|koKR|jaJP|zhCN|zhTW)$/);
allow('mode', /^(?:picker|quests|modules)$/);
allow('last.path', /^(?:empty|nameplate|keep|name|nameplateName)$/);
allow('last.result', /^(?:matched|missed)$/);
allow('trackerError', /^(?:questie|ellesmere|flareUI|oneMoreQuest|daylightUI|queston)$/);
allow('wowProError', /^(?:IsEnabled|Leveling\.IsEnabled|ActiveStepIndex|QIDsInTable)$/);
allow('scanError', /^(?:apiMissing|filterMissing|logPending)$/);
allow('combat last.combat masterAllModules myTargetsIntegration restedXPIntegration rareScannerIntegration itemTreeIntegration polestarIntegration followTheArrowIntegration guidelimeIntegration adventureGuideIntegration wowProIntegration openXPIntegration rareScannerZone showPickerArrow showTooltips hidden hotkeysOnly masterHidden watchedOnly trackerNearbyOnly', /^[01]$/);

const addons = ['QuestieDB', 'Questie', 'RXPGuides', 'Polestar', 'FollowTheArrow', 'Guidelime',
    'AdventureGuideForever', 'RareScanner', 'SilverDragon', 'ItemTree', 'EllesmereUIQuestTracker',
    'FlareUI', 'OneMoreQuest', 'DaylightUI_Quests', 'QuestonForever', 'WoWPro', 'OpenXP'];
for (const name of addons) {
    rules.set(name, /^(?:missing|available|active|incompatible)$/);
    rules.set(name + '.version', version);
}

rules.set('WoWPro', /^(?:missing|available|active|incompatible|error)$/);

// Retain the legacy states. Only tracker integrations may report row visibility.
for (const name of ['Questie', 'EllesmereUIQuestTracker', 'FlareUI', 'OneMoreQuest', 'DaylightUI_Quests', 'QuestonForever']) {
    rules.set(name, /^(?:missing|available|active|incompatible|disabled|enabled|hidden)$/);
}

export function decodeNextDiagnostics(input) {
    if (input == null || input === '') return null;
    if (typeof input !== 'string') throw new Error('Diagnostics must be text.');
    if (input.length > 4096) throw new Error('Diagnostics exceed the 4096-character limit.');
    const text = input.trim();
    if (!text) return null;

    const prefix = /^(?:NEXT1(\|)|NEXT2(;))/.exec(text);
    if (!prefix) throw new Error('Unsupported Next! diagnostics format.');
    const payload = text.slice(prefix[0].length);
    if (!payload) throw new Error('Diagnostics contain no fields.');
    const fields = payload.split(prefix[1] ?? prefix[2]);
    const values = {};
    for (const rawField of fields) {
        // A Markdown copy can escape the dot in an addon's version key.
        const field = rawField.replace(/^([A-Za-z_]+)\\(?=\.version=)/, '$1');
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
