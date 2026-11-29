import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// True when the app is built as a self-contained demo:
/// `flutter build web --dart-define=DEMO_MODE=true`
///
/// In demo mode every API call is answered locally with simulated data, so the
/// app can be tried in a browser without a running backend.
const bool kDemoMode = bool.fromEnvironment('DEMO_MODE');

class _Reply {
  const _Reply(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
}

/// A Dio adapter that never touches the network. It mimics the Engipedia REST
/// API (auth, subjects, progress, community, AI chat) with in-memory data, so
/// likes, comments, new posts and enrolments behave realistically during a
/// session.
class DemoHttpClientAdapter implements HttpClientAdapter {
  DemoHttpClientAdapter() {
    _seed();
  }

  static const String _token = 'demo-token';
  static const String _userId = 'demo-user';

  String _userName = 'Demo Student';
  String _userEmail = 'demo@engipedia.app';
  int _idCounter = 100;
  int _totalMinutes = 1260;
  final int _streak = 6;

  // Minutes studied per day for the last 7 days (oldest first).
  final List<int> _dailyMinutes = <int>[45, 90, 30, 120, 60, 75, 20];

  final List<Map<String, dynamic>> _subjects = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> _enrolled = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> _posts = <Map<String, dynamic>>[];

  // ---------------------------------------------------------------------------
  // HttpClientAdapter
  // ---------------------------------------------------------------------------

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Small delay so loading states are visible, like a real request.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final List<String> segments =
        options.uri.pathSegments.where((s) => s.isNotEmpty).toList();

    _Reply reply;
    try {
      reply = _route(
        options.method.toUpperCase(),
        segments,
        _asMap(options.data),
      );
    } catch (e) {
      reply = _Reply(500, <String, dynamic>{
        'success': false,
        'error': 'Demo server error: $e',
      });
    }

    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  // ---------------------------------------------------------------------------
  // Routing
  // ---------------------------------------------------------------------------

  _Reply _route(String method, List<String> s, Map<String, dynamic> body) {
    if (s.length < 2 || s[0] != 'api') return _notFound();

    final String group = s[1];
    final String? a = s.length > 2 ? s[2] : null;
    final String? b = s.length > 3 ? s[3] : null;

    if (group == 'auth') return _auth(a, body);
    if (group == 'subjects') return _subjectsRoute(method, a, b);
    if (group == 'lectures') return _ok(<String, dynamic>{'data': <dynamic>[]});
    if (group == 'student') return _student(a, b, body);
    if (group == 'community') return _community(method, a, b, body);
    if (group == 'ai' && a == 'chat') return _ai(body);
    return _notFound();
  }

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  _Reply _auth(String? action, Map<String, dynamic> body) {
    if (action == 'login') {
      final String email = (body['email'] ?? '').toString().trim();
      if (email.isNotEmpty) {
        _userEmail = email;
        _userName = _nameFromEmail(email);
      }
      return _ok(<String, dynamic>{
        'token': _token,
        '_id': _userId,
        'name': _userName,
      });
    }
    if (action == 'register') {
      final String name = (body['name'] ?? '').toString().trim();
      final String email = (body['email'] ?? '').toString().trim();
      if (name.isNotEmpty) _userName = name;
      if (email.isNotEmpty) _userEmail = email;
      return _ok(<String, dynamic>{
        'token': _token,
        '_id': _userId,
        'name': _userName,
      });
    }
    if (action == 'social') {
      return _ok(<String, dynamic>{
        'token': _token,
        'user': <String, dynamic>{'id': _userId},
      });
    }
    if (action == 'me') {
      return _ok(<String, dynamic>{
        'data': <String, dynamic>{
          '_id': _userId,
          'name': _userName,
          'email': _userEmail,
        },
      });
    }
    if (action == 'forgotpassword') {
      return _ok(<String, dynamic>{
        'data': 'Password reset code sent (demo: enter any code)',
      });
    }
    if (action == 'resetpassword') {
      return _ok(<String, dynamic>{'token': _token});
    }
    if (action == 'logout' ||
        action == 'updatedetails' ||
        action == 'updatepassword') {
      return _ok(<String, dynamic>{});
    }
    return _notFound();
  }

  // ---------------------------------------------------------------------------
  // Subjects (courses)
  // ---------------------------------------------------------------------------

  _Reply _subjectsRoute(String method, String? a, String? b) {
    if (a == null) return _ok(<String, dynamic>{'data': _subjects});
    if (a == 'enrolled') return _ok(<String, dynamic>{'data': _enrolled});

    final Map<String, dynamic>? subject = _findById(_subjects, a);
    if (subject == null) return _notFound();

    if (b == 'enroll' && method == 'POST') {
      final bool already = _enrolled.any(
        (e) => (e['course'] as Map<String, dynamic>)['_id'] == a,
      );
      if (!already) {
        _enrolled.add(<String, dynamic>{
          '_id': 'enr-${_idCounter++}',
          'course': <String, dynamic>{
            '_id': a,
            'name': subject['name'],
          },
          'progress': 0,
          'completed': false,
          'enrolledAt': _isoDaysAgo(0),
        });
      }
      return _ok(<String, dynamic>{});
    }
    if (b == 'lectures') return _ok(<String, dynamic>{'data': <dynamic>[]});

    return _ok(<String, dynamic>{'data': subject});
  }

  // ---------------------------------------------------------------------------
  // Student progress
  // ---------------------------------------------------------------------------

  _Reply _student(String? a, String? b, Map<String, dynamic> body) {
    if (a == 'stats') {
      final DateTime now = DateTime.now();
      final List<Map<String, dynamic>> daily = <Map<String, dynamic>>[];
      for (int i = 0; i < _dailyMinutes.length; i++) {
        final DateTime day =
            now.subtract(Duration(days: _dailyMinutes.length - 1 - i));
        daily.add(<String, dynamic>{
          'date': day.toIso8601String().split('T').first,
          'minutes': _dailyMinutes[i],
        });
      }
      return _ok(<String, dynamic>{
        'data': <String, dynamic>{
          'streak': _streak,
          'lastStudyDate': now.toUtc().toIso8601String(),
          'totalStudyMinutes': _totalMinutes,
          'dailyActivity': daily,
        },
      });
    }
    if (a == 'log-time') {
      final int minutes = _toInt(body['minutes']);
      _totalMinutes += minutes;
      _dailyMinutes[_dailyMinutes.length - 1] += minutes;
      return _ok(<String, dynamic>{});
    }
    if (a == 'course' && b != null) {
      final int progress = _toInt(body['progress']);
      for (final Map<String, dynamic> e in _enrolled) {
        if ((e['course'] as Map<String, dynamic>)['_id'] == b) {
          e['progress'] = progress;
          e['completed'] = progress >= 100;
        }
      }
      return _ok(<String, dynamic>{});
    }
    return _notFound();
  }

  // ---------------------------------------------------------------------------
  // Community
  // ---------------------------------------------------------------------------

  _Reply _community(
    String method,
    String? a,
    String? b,
    Map<String, dynamic> body,
  ) {
    if (a == null) {
      if (method == 'POST') {
        final String title = (body['title'] ?? '').toString().trim();
        final String content = (body['content'] ?? '').toString().trim();
        final Map<String, dynamic> post = <String, dynamic>{
          '_id': 'post-${_idCounter++}',
          'title': title.isEmpty ? 'New post' : title,
          'content': content,
          'image': null,
          'user': <String, dynamic>{'_id': _userId, 'name': _userName},
          'likes': <dynamic>[],
          'comments': <dynamic>[],
          'createdAt': _isoDaysAgo(0),
        };
        _posts.insert(0, post);
        return _ok(<String, dynamic>{'data': post});
      }
      return _ok(<String, dynamic>{'data': _posts});
    }

    if (a == 'user' && b != null) {
      final List<Map<String, dynamic>> mine = _posts
          .where((p) => (p['user'] as Map<String, dynamic>)['_id'] == b)
          .toList();
      return _ok(<String, dynamic>{'data': mine});
    }

    if (a == 'like' && b != null) {
      final Map<String, dynamic>? post = _findById(_posts, b);
      if (post == null) return _notFound();
      final List<dynamic> likes = List<dynamic>.from(post['likes'] as List);
      if (likes.contains(_userId)) {
        likes.remove(_userId);
      } else {
        likes.add(_userId);
      }
      post['likes'] = likes;
      return _ok(<String, dynamic>{'data': post});
    }

    if (a == 'comment' && b != null) {
      final Map<String, dynamic>? post = _findById(_posts, b);
      if (post == null) return _notFound();
      final String text = (body['content'] ?? body['text'] ?? '').toString();
      final Map<String, dynamic> comment = <String, dynamic>{
        'user': <String, dynamic>{'_id': _userId, 'name': _userName},
        'name': _userName,
        'text': text,
        'date': _isoDaysAgo(0),
      };
      final List<dynamic> comments =
          List<dynamic>.from(post['comments'] as List);
      comments.add(comment);
      post['comments'] = comments;
      return _ok(<String, dynamic>{'data': comment});
    }

    if (method == 'DELETE') {
      _posts.removeWhere((p) => p['_id'] == a);
      return _ok(<String, dynamic>{});
    }

    return _notFound();
  }

  // ---------------------------------------------------------------------------
  // AI assistant
  // ---------------------------------------------------------------------------

  _Reply _ai(Map<String, dynamic> body) {
    final String question = (body['question'] ?? '').toString();
    return _Reply(200, <String, dynamic>{'answer': _answer(question)});
  }

  String _answer(String question) {
    final String q = question.toLowerCase();
    final bool arabic = RegExp(r'[؀-ۿ]').hasMatch(question);

    if (q.contains('tcp') || q.contains('udp')) {
      return 'TCP vs UDP\n\n'
          'TCP is connection-oriented: it sets up a connection with a '
          'handshake, guarantees ordered and reliable delivery, and '
          'retransmits lost packets. It is used for web pages, email and file '
          'transfer.\n\n'
          'UDP is connectionless: no handshake, no ordering and no '
          'retransmission, so it is faster and lighter. It is used for video '
          'calls, online games and DNS.\n\n'
          'Rule of thumb: choose TCP when every byte must arrive, and UDP '
          'when speed matters more than perfection.';
    }
    if (q.contains('oop') ||
        q.contains('object-oriented') ||
        q.contains('object oriented')) {
      return 'OOP in a nutshell\n\n'
          '1. Encapsulation: bundle data and the methods that use it, and '
          'hide the internals.\n'
          '2. Abstraction: expose only what the user of a class needs.\n'
          '3. Inheritance: a class can reuse and extend another class.\n'
          '4. Polymorphism: the same call behaves differently depending on '
          'the object.\n\n'
          'Together they make code easier to reuse, test and maintain.';
    }
    if (q.contains('calculus') ||
        q.contains('derivative') ||
        q.contains('integral')) {
      return 'Calculus quick guide\n\n'
          'A derivative measures how fast a function changes (the slope of '
          'its curve). An integral accumulates quantities, such as the area '
          'under a curve. The Fundamental Theorem of Calculus links the two: '
          'differentiation and integration are inverse operations.\n\n'
          'Tell me which topic you are stuck on (limits, derivatives, '
          'integrals or series) and I will walk through an example.';
    }
    if (arabic) {
      return 'أهلاً بيك! ده الوضع التجريبي لـ Engipedia، فالردود هنا '
          'جاهزة ومحاكاة. جرّب تسأل عن: TCP vs UDP، أو OOP، أو Calculus.';
    }
    return 'Hi! This is the Engipedia demo, so my answers here are '
        'simulated. Try asking about "TCP vs UDP", "OOP concepts" or '
        '"Calculus" to see how the study assistant responds.';
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  _Reply _ok(Map<String, dynamic> extra) =>
      _Reply(200, <String, dynamic>{'success': true, ...extra});

  _Reply _notFound() => const _Reply(404, <String, dynamic>{
        'success': false,
        'error': 'Not found (demo)',
        'message': 'Not found (demo)',
      });

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  Map<String, dynamic>? _findById(List<Map<String, dynamic>> list, String id) {
    for (final Map<String, dynamic> item in list) {
      if (item['_id'] == id) return item;
    }
    return null;
  }

  String _isoDaysAgo(int days) =>
      DateTime.now().subtract(Duration(days: days)).toUtc().toIso8601String();

  String _nameFromEmail(String email) {
    final String local = email.split('@').first;
    final List<String> parts = local
        .split(RegExp(r'[._\-\s]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'Demo Student';
    return parts.map((p) => p[0].toUpperCase() + p.substring(1)).join(' ');
  }

  // ---------------------------------------------------------------------------
  // Seed data
  // ---------------------------------------------------------------------------

  void _seed() {
    const String dept = 'Communications and Computers Engineering';

    void subject(
      String id,
      String name,
      String code,
      String year,
      String instructor,
      String description,
    ) {
      _subjects.add(<String, dynamic>{
        '_id': id,
        'name': name,
        'code': code,
        'description': description,
        'department': dept,
        'year': year,
        'driveLink': 'https://drive.google.com',
        'instructor': instructor,
        'createdAt': _isoDaysAgo(90),
      });
    }

    subject('sub-programming', 'Programming Fundamentals', 'CCE101', '1',
        'Dr. Mona Fathy',
        'Core programming concepts: variables, control flow, functions and problem solving.');
    subject('sub-logic', 'Digital Logic Design', 'CCE102', '1',
        'Dr. Karim Adel',
        'Boolean algebra, combinational and sequential circuits, and finite state machines.');
    subject('sub-math', 'Engineering Mathematics', 'MTH101', '1',
        'Dr. Laila Ibrahim',
        'Calculus, linear algebra and differential equations for engineers.');
    subject('sub-ds', 'Data Structures', 'CCE201', '2', 'Dr. Omar Hassan',
        'Arrays, linked lists, stacks, queues, trees, graphs and hash tables.');
    subject('sub-oop', 'Object-Oriented Programming', 'CCE202', '2',
        'Dr. Mona Fathy',
        'Classes, inheritance, polymorphism and design principles in practice.');
    subject('sub-signals', 'Signals and Systems', 'CCE203', '2',
        'Dr. Sarah Mansour',
        'Continuous and discrete signals, convolution, Fourier and Laplace transforms.');
    subject('sub-arch', 'Computer Architecture', 'CCE301', '3',
        'Dr. Sarah Mansour',
        'Processor design, pipelining, memory hierarchy and instruction set architecture.');
    subject('sub-networks', 'Computer Networks', 'CCE302', '3',
        'Dr. Omar Hassan',
        'Network layers, TCP/IP, routing, switching and network security basics.');
    subject('sub-os', 'Operating Systems', 'CCE303', '3', 'Dr. Karim Adel',
        'Processes, threads, scheduling, memory management and file systems.');
    subject('sub-algo', 'Algorithms', 'CCE304', '3', 'Dr. Laila Ibrahim',
        'Algorithm design and analysis: sorting, dynamic programming and graph algorithms.');
    subject('sub-se', 'Software Engineering', 'CCE401', '4', 'Dr. Mona Fathy',
        'Requirements, design patterns, testing and agile project delivery.');
    subject('sub-ml', 'Machine Learning', 'CCE402', '4', 'Dr. Omar Hassan',
        'Supervised and unsupervised learning, model evaluation and neural networks.');
    subject('sub-embedded', 'Embedded Systems', 'CCE403', '4',
        'Dr. Karim Adel',
        'Microcontrollers, interfacing, real-time operating systems and IoT.');
    subject('sub-comm', 'Digital Communications', 'CCE404', '4',
        'Dr. Sarah Mansour',
        'Modulation, coding, channel capacity and wireless communication systems.');

    void enrol(String id, String courseId, String name, int progress) {
      _enrolled.add(<String, dynamic>{
        '_id': id,
        'course': <String, dynamic>{'_id': courseId, 'name': name},
        'progress': progress,
        'completed': progress >= 100,
        'enrolledAt': _isoDaysAgo(30),
      });
    }

    enrol('enr-1', 'sub-ds', 'Data Structures', 72);
    enrol('enr-2', 'sub-networks', 'Computer Networks', 35);
    enrol('enr-3', 'sub-oop', 'Object-Oriented Programming', 100);

    Map<String, dynamic> author(String id, String name) =>
        <String, dynamic>{'_id': id, 'name': name};

    Map<String, dynamic> comment(String id, String name, String text, int days) =>
        <String, dynamic>{
          'user': author(id, name),
          'name': name,
          'text': text,
          'date': _isoDaysAgo(days),
        };

    _posts.addAll(<Map<String, dynamic>>[
      <String, dynamic>{
        '_id': 'post-1',
        'title': 'Best way to prepare for the Data Structures midterm?',
        'content':
            'I finished all the lectures but trees and graphs still confuse me. '
                'How are you all practising before the exam?',
        'image': null,
        'user': author('u-sara', 'Sara Ahmed'),
        'likes': <dynamic>['u-omar', 'u-nour', 'u-youssef'],
        'comments': <dynamic>[
          comment('u-omar', 'Omar Khaled',
              'Draw the trees by hand first, then code them. It helped me a lot.', 0),
          comment('u-nour', 'Nour Hassan',
              'Solve the past exams from the course folder, they repeat patterns.', 0),
        ],
        'createdAt': _isoDaysAgo(0),
      },
      <String, dynamic>{
        '_id': 'post-2',
        'title': 'Study group for Computer Networks',
        'content':
            'Starting a weekly study group on Sundays at 6 PM to go through the '
                'TCP/IP model and subnetting problems. Anyone interested?',
        'image': null,
        'user': author('u-omar', 'Omar Khaled'),
        'likes': <dynamic>['u-sara', 'u-nour'],
        'comments': <dynamic>[
          comment('u-youssef', 'Youssef Adel', 'Count me in!', 1),
        ],
        'createdAt': _isoDaysAgo(1),
      },
      <String, dynamic>{
        '_id': 'post-3',
        'title': 'Tip: use the AI assistant to summarise lectures',
        'content':
            'Paste a lecture outline into the assistant and ask for a one-page '
                'summary. It saved me hours before the Algorithms quiz.',
        'image': null,
        'user': author('u-nour', 'Nour Hassan'),
        'likes': <dynamic>['u-sara'],
        'comments': <dynamic>[],
        'createdAt': _isoDaysAgo(2),
      },
      <String, dynamic>{
        '_id': 'post-4',
        'title': 'Where can I find the Signals and Systems lecture notes?',
        'content':
            'Looking for the notes of the Fourier transform chapter. '
                'Are they uploaded under the course page?',
        'image': null,
        'user': author('u-youssef', 'Youssef Adel'),
        'likes': <dynamic>[],
        'comments': <dynamic>[
          comment('u-sara', 'Sara Ahmed',
              'Yes, open the course and check the curriculum section.', 3),
        ],
        'createdAt': _isoDaysAgo(3),
      },
    ]);
  }
}
