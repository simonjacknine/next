import unittest

import test_quest_targets as addon


class AdventureGuideTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_master_reads_active_stops_and_falls_back_when_guidance_stops(self):
        self.lua.execute(r'''
            GetBuildInfo=function() return '', '', '', 16001 end
            LibQuestieDB={
                flavor={name='Forever'}, RequireContract=function() return true end,
                l10n={currentLocale=GetLocale()}, Item={Get=function() end},
                Quest={Get=function(id, field)
                    if id==2 and field=='name' then return 'Warme Felle' end
                    if id==2 and field=='finishedBy' then return {{21}, {99}} end
                    if id==3 and field=='startedBy' then return {{31}, {99}, {98}} end
                    if id==4 and field=='startedBy' then return {{}, {99}} end
                end},
                Npc={Get=function(id, field)
                    if field=='name' then return ({[21]='Quest Receiver',[31]='Quest Giver',[99]='Object'})[id] end
                end},
            }
            quests[2].ready=true
            boot()
            local app, master=NS.app, NS.UI.master
            assert(not master.entry.names['Quest Giver'])
            local callback
            local status='running'
            local stop={kind='pickup',pickupQuests={3,4}}
            AdventureGuideForever={API={
                version=1,minor=8,Status=function() return status end,
                CurrentStop=function() return stop end,
                Subscribe=function(fn) callback=fn; return function() callback=nil end end,
                Pause=function() error('do not control the route') end,
            }}
            event('ADDON_LOADED','AdventureGuideForever'); flush()
            assert(master.entry.names['Quest Giver'] and master.entry.finisherNames['Quest Giver'])
            assert(not master.entry.names.Object)
            NS.UI.Settings(app)
            assert(NS.UI.settings.adventureGuideToggle:GetChecked())
            local function changed(change)
                callback({[change]=true}); flush()
            end
            stop={kind='guide', map=20, x=.2, y=.3}
            changed('stop')
            assert(not master.entry.names['Quest Giver'] and master.entry.names.Waldwolf)
            stop={kind='pickup',pickupQuests={3}}
            master.scripts.PreClick(master,'LeftButton',false)
            assert(master.entry.names['Quest Giver'])
            status='paused'
            changed('status')
            assert(not master.entry.names['Quest Giver'] and master.entry.names.Waldwolf)
            status='running'
            changed('journey')
            assert(master.entry.names['Quest Giver'])
            local before=master:GetAttribute('macrotext1')
            combat=true
            status=nil
            changed('status')
            assert(master:GetAttribute('macrotext1')==before)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(not master.entry.names['Quest Giver'])
            status='running'
            app.db.adventureGuideIntegration=false
            master.scripts.PreClick(master,'LeftButton',false)
            assert(not master.entry.names['Quest Giver'])
            app.db.adventureGuideIntegration=true
            app.db.masterAllModules=false
            master.scripts.PreClick(master,'LeftButton',false)
            assert(not master.entry.names['Quest Giver'])
            app.db.masterAllModules=true
            stop={kind='town',turninQuests={2},objectiveQuests={1}}
            local names, friendly=NS.AdventureGuide.Targets(app)
            assert(#names==2 and friendly['Quest Receiver'] and not friendly.Waldwolf)
            Polestar={Engine={
                GetStepIndex=function() return 1 end,
                GetStepView=function() return {goals={{status='active',t='talk',npcName='Other Guide NPC'}}} end,
            }}
            app.db.adventureGuideIntegration=false
            master.scripts.PreClick(master,'LeftButton',false)
            assert(master.entry.names['Other Guide NPC'] and not master.entry.names['Quest Giver'])
            AdventureGuideForever=nil
            app.db.adventureGuideIntegration=true
            master.scripts.PreClick(master,'LeftButton',false)
            assert(master.entry.names.Waldwolf and not master.entry.names['Quest Giver'])
        ''')
