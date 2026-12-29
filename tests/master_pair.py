"""Exercise the published Master inputs using the modular ZIP load order."""
import argparse
from pathlib import Path
import unittest
from xml.etree import ElementTree
from zipfile import ZipFile

from pilot_pair import client, connect, load_core, plugin
from test_master_activation import MasterActivationTests


def check_master(connect_path, core_zip, restedxp):
    with ZipFile(core_zip) as archive:
        bindings = ElementTree.fromstring(archive.read("QuestTargets/Bindings.xml"))
        binding = bindings.find("Binding[@header='QUESTTARGETS']").get("name")

    class PackagedMaster(MasterActivationTests):
        def setUp(self):
            self.lua = client()
            self.lua.execute('C_AddOns={IsAddOnLoaded=function(n) return n=="RXPGuides" end}')
            connect(self.lua, connect_path)
            load_core(self.lua, core_zip)
            plugin(self.lua, restedxp, "RXPGuides", "restedxp")
            self.lua.execute('assert(NextAPI and NextConnectAPI.GetEngineStatus()=="READY")')

        def master_binding(self):
            return binding

        def test_same_timer_consumes_both_guide_and_plate_changes_once(self):
            self.gold_dust()
            self.lua.execute("""
                nameplates,units={},{}
                assert(click(true):find("Kobold Miner",1,true))
                flush()
                local reads,armed=0,0
                local get=C_NamePlate.GetNamePlates
                local arm=NS.TargetActions.SyncMaster
                C_NamePlate.GetNamePlates=function() reads=reads+1;return get() end
                NS.TargetActions.SyncMaster=function(...) armed=armed+1;return arm(...) end
                plate("Kobold Miner","Gold Dust Exchange","Gold Dust: 0/10")
                event("NAME_PLATE_UNIT_ADDED","nameplate1")
                local handle=peer.byId["jacknine.next.restedxp"].handle
                assert(NextConnectAPI.Invalidate(handle,"step"))
                flush()
                assert(not NS.SourceRegistry.pending and not NS.app.scanPending)
                assert(armed==1 and reads==1, "arms="..armed.." scans="..reads)
                assert(macroBody:find("Kobold Miner",1,true))
                assert(master.searchPass and master.searchPass.count==2)
            """)

    # Exercise native quests and the optional guide, with and without a managed slot.
    suite = unittest.TestSuite(PackagedMaster(name) for name in (
        "test_same_timer_consumes_both_guide_and_plate_changes_once",
        "test_guide_retries_a_new_plate_on_all_clients_even_without_quest_scans",
        "test_gold_dust_search_reaches_visible_tunneler_on_each_master_input",
        "test_newly_visible_miner_gets_one_retry_without_starving_the_tunneler",
        "test_visible_miner_is_prepared_before_lockdown_without_spending_another_click",
        "test_idle_misses_expire_even_with_background_updates",
        "test_large_steps_reconsider_the_nearest_name_without_restarting_every_press",
        "test_unrepresentable_first_name_does_not_block_the_rest_of_a_moving_guide",
        "test_prepared_slot_misses_do_not_ping_pong_between_changing_leaders",
        "test_new_visible_leader_precedes_a_retry_after_the_guide_reorders",
        "test_plate_retry_with_managed_slot_disabled_uses_the_button_only",
        "test_plate_refresh_replaces_stale_evidence_and_respects_unit_filters",
        "test_retail_quest_without_spawn_distances_prepares_the_visible_mob",
    ))
    if not unittest.TextTestRunner().run(suite).wasSuccessful():
        raise SystemExit("Packaged Master regression")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("connect", type=Path)
    parser.add_argument("restedxp", type=Path)
    parser.add_argument("--core", type=Path, required=True)
    args = parser.parse_args()
    check_master(args.connect, args.core, args.restedxp)
