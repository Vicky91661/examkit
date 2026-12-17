/// What the student is preparing for, asked once after sign-in (and editable
/// from Jobs and Profile). Goals decide which jobs show first and which
/// catalog exams are followed for official notices.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/data_changes.dart';
import '../../feed/data/notice.dart';

enum GoalGroup { entrance, government }

/// Ids are stored and appear in the feed (`job.goals`): never rename one.
enum Goal {
  jee('jee', GoalGroup.entrance, ['nta-jee-main']),
  neet('neet', GoalGroup.entrance, ['nta-neet-ug']),
  neetPg('neet-pg', GoalGroup.entrance, []),
  cuet('cuet', GoalGroup.entrance, []),
  clat('clat', GoalGroup.entrance, []),
  cat('cat', GoalGroup.entrance, []),
  gate('gate', GoalGroup.entrance, []),
  upsc('upsc', GoalGroup.government, ['upsc-cse']),
  statePsc('state-psc', GoalGroup.government, [
    'bpsc-cce', 'rpsc-ras', 'tnpsc-group4', 'kpsc-kas',
    'uppsc-pcs', 'mppsc-sse', 'cgpsc-sse', 'apsc-cce', 'kerala-psc-otr',
  ]),
  ssc('ssc', GoalGroup.government, ['ssc-cgl', 'ssc-cpo-si', 'ssc-chsl', 'ssc-mts', 'ssc-gd']),
  railways('railways', GoalGroup.government, ['rrb-ntpc', 'rrb-ntpc-ug']),
  banking('banking', GoalGroup.government, ['ibps-po', 'ibps-clerk', 'sbi-po', 'sbi-clerk']),
  // State police exams are followed only for the student's own state (see goalExamIds).
  police('police', GoalGroup.government, [
    'ssc-gd', 'ssc-cpo-si',
    'br-police-si', 'br-police-constable', 'up-police-si',
    'mp-police-constable', 'mp-police-asi', 'tn-police-si', 'tn-police-constable',
    'hr-police-constable', 'gj-police-lrd', 'gj-police-psi',
    'wb-police-constable', 'wb-police-si', 'as-police-constable', 'as-police-si',
    'uk-police-si', 'uk-police-constable', 'mh-police-constable',
  ]),
  defence('defence', GoalGroup.government, ['army-agniveer', 'navy-agniveer']),
  teaching('teaching', GoalGroup.government, ['ctet', 'bpsc-tre', 'upessc-assistant-teacher', 'upessc-tgt', 'upessc-pgt', 'upessc-principal', 'upessc-headmaster', 'uptet', 'htet', 'otet']),
  judiciary('judiciary', GoalGroup.government, ['uppsc-pcs-j', 'bpsc-bjse']),
  agriculture('agriculture', GoalGroup.government, ['icar-t3-t4']),
  stateJobs('state-jobs', GoalGroup.government, ['dsssb', 'bssc-inter', 'bssc-cgl', 'uk-graduate-level']);

  const Goal(this.id, this.group, this.examIds);
  final String id;
  final GoalGroup group;

  /// Catalog exams whose notices a student with this goal wants.
  final List<String> examIds;

  static final _byId = {for (final g in values) g.id: g};
  static Goal? byId(String id) => _byId[id];
}

/// Goal ids a job notice is tagged with; ids this version doesn't know are
/// left out.
Set<Goal> goalsOf(Notice n) => {
      for (final id in n.job?.goals ?? const <String>[])
        ?Goal.byId(id),
    };

/// Jobs for [goals]; every job when no goals are set.
List<Notice> forGoals(List<Notice> jobs, Set<Goal> goals) =>
    goals.isEmpty ? jobs : [for (final n in jobs) if (goalsOf(n).any(goals.contains)) n];

/// Catalog exams followed because of [goals]. An exam of one state (its
/// `state` in [examStates]) is followed only when it is the student's
/// [homeState]; with no home state set, every one is, so nothing is missed.
Set<String> goalExamIds(Set<Goal> goals, {Map<String, String> examStates = const {}, String homeState = ''}) {
  final home = homeState.trim().toLowerCase();
  return {
    for (final g in goals)
      for (final id in g.examIds)
        if (home.isEmpty || (examStates[id]?.trim().toLowerCase() ?? home) == home) id,
  };
}

/// The student's own state from the Master Profile: domicile state, else
/// the state of their address; '' when neither is filled in.
String homeStateOf(Map<String, String> profile) => (profile['domicileState'] ?? profile['state'] ?? '').trim();

const _goalsKey = 'goals';

Future<Set<Goal>?> loadGoals() async {
  final ids = (await SharedPreferences.getInstance()).getStringList(_goalsKey);
  return ids == null ? null : {for (final id in ids) ?Goal.byId(id)};
}

/// Saves the goals; null forgets them so the student is asked again.
Future<void> saveGoals(Set<Goal>? goals) async {
  final prefs = await SharedPreferences.getInstance();
  goals == null
      ? await prefs.remove(_goalsKey)
      : await prefs.setStringList(_goalsKey, [for (final g in goals) g.id]..sort());
}

/// The student's goals; null until they have been asked and answered.
class GoalsNotifier extends AsyncNotifier<Set<Goal>?> {
  @override
  Future<Set<Goal>?> build() => loadGoals();

  Future<void> set(Set<Goal> goals) async {
    state = AsyncData({...goals});
    await saveGoals(goals);
    await DataChanges.mark(); // part of the backup
  }

  /// After a restore wrote new goals to storage.
  Future<void> reload() async => state = AsyncData(await loadGoals());
}

final goalsProvider = AsyncNotifierProvider<GoalsNotifier, Set<Goal>?>(GoalsNotifier.new);
