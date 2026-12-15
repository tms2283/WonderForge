#!/usr/bin/env python3
"""Original replayability extras: 12 test rigs and 18 optional personal honors."""
from __future__ import annotations
from pathlib import Path
import json

ROOT=Path(__file__).resolve().parents[1]

CHALLENGES=[
('valley_bridge_lab','Bridge Load Lab','Founders Valley','Construct a short span, then compare two equal-mass controlled passes.','midspan_deflection_m','min','m','Same cart mass, same approach speed and same span.','No success without a real in-engine load response.'),
('gentle_delivery','Gentlest Delivery','Founders Valley','Safely transport fragile cargo across a visibly rough road.','cargo_shock_index','min','game-shock','Fixed cargo mass and measured course length.','Cargo must arrive intact; simply driving slowly forever is not a valid completed run.'),
('sky_kite_cup','Kite Calm Cup','Sky Citadels','Build the most controlled kite flight through three gust windows.','platform_swing_deg','min','degrees','Same gust seed, line length and safe launch positions.','Any failed tether attachment aborts without leaderboard entry.'),
('sky_lift_efficiency','Counterweight Challenge','Sky Citadels','Move a fixed cargo load up a safe lift with minimal game-model energy.','energy_used_units','min','units','Equal cargo and start/end heights.','Avoid the dangerous trick of letting the load fall; brake and travel verified.'),
('copper_clock_trial','Clockmaker Precision Trial','Copperwild','Tune an oscillator using reference data, then compare elapsed drift.','time_drift_s_per_hour','min','s/hour','Same target interval and initial reference trace.','No manual rewrite of reported elapsed time.'),
('copper_sorting','Conveyor Reliability Cup','Copperwild','Sort a mixed shipment with a small stream of unknown items.','sorting_accuracy_pct','max','percent','Same shuffled seed and sample count, including decoys.','Rejects missing parcels and label-only assertions.'),
('crystal_echo_map','Echo Cartographer','Crystal Deep','Find a hidden resonant wall with three observation locations.','echo_location_error_m','min','m','Same cavern seed and measurement noise assumptions.','Visual subtitling and text route available.'),
('crystal_gravity_cart','Cave Haulage','Crystal Deep','Move a fixed cargo mass up a short track while protecting the mine crew.','cargo_delivered_kg','max','kg','Same input energy budget, grade and safe hauling route.','Overturned carts and uncontrolled drops score zero.'),
('verdant_water_share','Equal Water Challenge','Verdant Circuit','Deliver water evenly to two flower beds without draining the frog pond.','water_distribution_variance_pct','min','percent','Equal input water budget and observation intervals.','Must satisfy a minimum ecological water reserve.'),
('verdant_bee_route','Pollinator Precision','Verdant Circuit','Navigate a robot to flowers with minimal wasted travel.','pollination_route_accuracy_pct','max','percent','Same route map, weather window and battery capacity.','Wildlife collision triggers a friendly retry, not a score.'),
('ember_slow_race','World Slow-Rover Championship','Ember Frontier','Finish three gates with gentle controls, stable cargo and a strict moving-time window.','smooth_run_score','max','game-score','Same rough road, three checkpoints and no stopping timer.','AFK time or deliberately damaging the rover does not count.'),
('ember_storm_warning','Early Warning Relay','Ember Frontier','Create a robust accessible signal chain that warns settlements before a simulated gust.','storm_warning_lead_s','max','s','Same seeded storm path, sensor and signal latency budgets.','Cannot score by issuing nonstop false alarms; false-positive cap applies.')
]

HONORS=[
('first_question','A Better Question','Write one valid hypothesis before a controlled test.','maker_journal_predicted_before_test','journal-only'),
('two_solutions','Two Roads Forward','Demonstrate two different valid solutions to the same authored task.','two_solution_families_verified','cosmetic'),
('bridge_builder','Promises Kept','Repair the Valley bridge and verify a cart crossing.','almanac.world.001','cosmetic'),
('oven_hero','Warm Bread, Cool Head','Power the Festival Windmill and bakery through an actual trial.','almanac.world.002','cosmetic'),
('delicate_courier','Handle With Curiosity','Transport a fragile crate using measured shock reduction.','almanac.world.003','cosmetic'),
('steady_hand','Slow Is a Superpower','Finish a time-tracked slow rover event with a stability score above threshold.','almanac.challenge.ember_slow_race','cosmetic'),
('many_revisions','Prototype No. 7','Record seven personally initiated tests without erasing earlier attempts.','journal_seven_trials','museum-sticker'),
('model_disagrees','Respect the Error Bar','Publish a forecast that explicitly reports uncertainty.','almanac.world.034','cosmetic'),
('safety_route','The Thoughtful Route','Complete an alternate path that protects wildlife or people.','verified_nonharm_alternative','cosmetic'),
('quiet_inventor','Quiet Genius','Complete an audio-accessible task using captions and visual controls.','accessible_visual_route_completed','cosmetic'),
('rescue_drones','Sky Orchard Steward','Recover orchard drones without frightening wildlife.','almanac.world.010','cosmetic'),
('clockwork_harmony','Clockwork Harmony','Synchronize the city by a reproducible reference test.','almanac.world.013','cosmetic'),
('cave_detective','Polite Echo','Map a hidden chamber with triangulation evidence.','almanac.world.019','cosmetic'),
('greenhouse_friend','Garden Listener','Fix the shutter feedback without removing its manual override.','almanac.world.025','cosmetic'),
('repair_not_replace','Fixer, Not a Thrower','Repair a used part and retest it rather than crafting a replacement.','repair_reused_tested_part','cosmetic'),
('curious_failure','A Glorious First Attempt','Voluntarily display a failed experiment and its learning note in the museum.','museum_consent_failure_display','museum-plaque'),
('friendship_forever','Design Relay','Deliberately share and improve a sanitized blueprint snapshot locally.','consented_team_forge_snapshot_comparison','cosmetic'),
('no_jokes','Quiet Please','Choose a reduced-chatter option and enjoy the world your way.','player_requested_quiet_humor','setting-only')
]


def build() -> None:
    data=ROOT/'data'
    docs=ROOT/'docs'
    data.mkdir(exist_ok=True)
    docs.mkdir(exist_ok=True)
    challenges=[]
    for key,title,region,hook,metric,goal,unit,conditions,guard in CHALLENGES:
        challenges.append({'id':'almanac.challenge.'+key,'title':title,'region':region,
           'hook':hook,'metric':metric,'score_goal':'lower_is_better' if goal=='min' else 'higher_is_better',
           'unit':unit,'fixed_test_conditions':conditions,'anticheat_and_failure_rule':guard,
           'reward':'Cosmetic event recognition only; no leaderboard required',
           'difficulty_adaptation':'Optional accessible route and bounded assistance, transparent game rules',
           'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    (data/'replay_challenges.json').write_text(json.dumps({'schema':'wonderforge.expansion.replay-challenges.v1',
       'status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED','challenges':challenges},indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    honors=[]
    for key,title,condition,tag,reward in HONORS:
        honors.append({'id':'almanac.honor.'+key,'title':title,'earned_by':condition,'verification_tag':tag,
          'reward_class':reward,'competitive_leaderboard_required':False,'repeat_grants_allowed':False,
          'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    (data/'honors.json').write_text(json.dumps({'schema':'wonderforge.expansion.honors.v1',
       'status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED','honors':honors},indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    lines=['# Optional Maker Games: 12 fair replayable challenges',
           'All values and physics models are proposed. These events must be genuinely measured in Godot before scoring. Keep leaderboards local/off by default, with no child ranking pressure.','']
    for c in challenges:
        lines += [f"## {c['title']} ({c['region']})",c['hook'],
          f"**Measured:** {c['metric']} ({c['unit']}); {c['score_goal'].replace('_',' ')}.",
          '**Same conditions:** '+c['fixed_test_conditions'],
          '**Exploit/failure guard:** '+c['anticheat_and_failure_rule'],'']
    lines += ['## Fairness and accessibility','Do not compare children against one another by default. Solo personal bests are optional, disclosed and editable. A failed test does not forfeit rare materials. Each challenge needs a real clock/route mechanism, explicit anti-AFK rules, tested alternate controls and no forced audio-only or reaction-timed prompts.']
    (docs/'REPLAYABLE-MAKER-GAMES.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
    print(f'Generated {len(challenges)} maker games and {len(honors)} honors.')

if __name__=='__main__':build()
