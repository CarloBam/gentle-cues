import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Topic {
  body(
    'Body language',
    'Faces, posture and gestures',
    0xffdbefe2,
    0xff22604e,
    Icons.waving_hand_outlined,
  ),
  words(
    'Words & tone',
    'Volume, hints and emphasis',
    0xffffe5d7,
    0xff97492e,
    Icons.graphic_eq_rounded,
  ),
  talk(
    'Conversation',
    'Joining, listening and leaving',
    0xffece5f9,
    0xff66518f,
    Icons.forum_outlined,
  ),
  space(
    'Personal space',
    'Distance, touch and choice',
    0xffdfedfa,
    0xff355e81,
    Icons.social_distance_rounded,
  ),
  culture(
    'Across cultures',
    'Customs and language',
    0xfffbebc7,
    0xff795618,
    Icons.public_rounded,
  ),
  digital(
    'Texts & calls',
    'Messages and online chats',
    0xfff6e2eb,
    0xff88465f,
    Icons.chat_bubble_outline_rounded,
  );

  const Topic(this.title, this.summary, this.tint, this.accent, this.icon);
  final int tint, accent;
  Color get background => Color(tint);
  Color get colour => Color(accent);
  final String title, summary;
  final IconData icon;
}

typedef Data = Map<String, dynamic>;

class Variation {
  Variation(Data v)
    : label = v['label'],
      detail = v['detail'],
      meaning = v['meaning'],
      phrase = v['phrase'];
  final String label, detail, meaning, phrase;
}

class Reply {
  Reply(Data v) : text = v['text'], note = v['note'];
  final String text, note;
}

class Source {
  Source(Data v)
    : title = v['title'],
      by = v['by'],
      note = v['note'],
      url = v['url'];
  final String title, by, note, url;
}

String normalise(String text) => text
    .toLowerCase()
    .replaceAll('é', 'e')
    .replaceAll(RegExp('[^a-z0-9 ]'), ' ')
    .trim();

class Moment {
  Moment(Data v)
    : id = v['id'],
      topic = Topic.values.byName(v['topic']),
      title = v['title'],
      art = v['art'],
      scene = v['scene'],
      read = v['read'],
      mix = v['mix'],
      detail = v['detail'],
      starter = v['starter'],
      keys = v['keys'],
      refs = List<String>.from(v['refs']),
      cases = (v['cases'] as List).cast<Data>().map(Variation.new).toList(),
      replies = (v['replies'] as List).cast<Data>().map(Reply.new).toList();
  final String id, title, art, scene, read, mix, keys, detail, starter;
  final Topic topic;
  final List<String> refs;
  final List<Variation> cases;
  final List<Reply> replies;

  late final _index = normalise(
    [
      title,
      keys,
      detail,
      starter,
      scene,
      read,
      mix,
      topic.title,
      for (final item in cases) '${item.detail} ${item.meaning} ${item.phrase}',
    ].join(' '),
  );
  bool matches(String query) =>
      normalise(query).split(' ').every(_index.contains);
}

class Guide extends ChangeNotifier {
  Guide(this.moments, this.sources, this._store) {
    try {
      final state = jsonDecode(_store?.getString(_key) ?? '{}') as Data;
      saved.addAll(
        List<String>.from(
          state['saved'] ?? [],
        ).where((id) => moments.any((m) => m.id == id)),
      );
      for (final p in Preference.values) {
        if (state[p.name] == true) _prefs.add(p);
      }
    } catch (_) {
      storageProblem = true;
    }
    if (_store == null) storageProblem = true;
  }

  static const _key = 'guide.v1';
  final List<Moment> moments;
  final Map<String, Source> sources;
  final SharedPreferences? _store;
  final Set<String> saved = {};
  final Set<Preference> _prefs = {};
  bool storageProblem = false;
  late final featured = moments.where((m) => m.art.isNotEmpty).toList()
    ..sort((a, b) => _order.indexOf(a.id).compareTo(_order.indexOf(b.id)));
  static const _order = [
    'glance',
    'volume',
    'overlap',
    'greeting',
    'point',
    'period',
    'arms',
    'nod',
  ];
  Moment find(String id) => moments.firstWhere((m) => m.id == id);

  static Future<Guide> load() async {
    final data = await Future.wait(
      [
        'moments',
        'sources',
      ].map((name) => rootBundle.loadString('assets/$name.json')),
    );
    final moments = (jsonDecode(data[0]) as List)
        .cast<Data>()
        .map(Moment.new)
        .toList();
    final sources = (jsonDecode(data[1]) as Data).map(
      (key, value) => MapEntry(key, Source(value)),
    );
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      /* Session-only mode. */
    }
    return Guide(moments, sources, prefs);
  }

  static Guide of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GuideScope>()!.notifier!;
  bool has(Preference pref) => _prefs.contains(pref);
  void toggle(String id) {
    if (!saved.remove(id)) saved.add(id);
    _persist();
  }

  void set(Preference pref, bool on) {
    on ? _prefs.add(pref) : _prefs.remove(pref);
    _persist();
  }

  void clear() {
    saved.clear();
    _prefs.clear();
    _persist();
  }

  Future<void> _pending = Future.value();
  void _persist() {
    notifyListeners();
    final snapshot = jsonEncode({
      'saved': saved.toList(),
      for (final p in _prefs) p.name: true,
    });
    _pending = _pending.then((_) async {
      bool ok = false;
      try {
        ok = await _store?.setString(_key, snapshot) ?? false;
      } catch (_) {
        ok = false;
      }
      if (storageProblem == ok) {
        storageProblem = !ok;
        notifyListeners();
      }
    });
  }

  Future<void> get settled => _pending;
}

enum Preference { larger, contrast, still, plain }

class GuideScope extends InheritedNotifier<Guide> {
  const GuideScope({super.key, required Guide guide, required super.child})
    : super(notifier: guide);
}
