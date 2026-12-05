import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

void main() {
  runApp(const GwkApp());
}

// ==========================================
// МОДЕЛИ ДАННЫХ
// ==========================================
class Exam {
  String id;
  String subject;
  String format;
  DateTime date;
  Exam(
      {required this.id,
      required this.subject,
      required this.format,
      required this.date});
}

class Topic {
  String id;
  String examId;
  String title;
  String description;
  int importance;
  int difficulty;
  Topic(
      {required this.id,
      required this.examId,
      required this.title,
      required this.description,
      required this.importance,
      required this.difficulty});
}

class Flashcard {
  String id;
  String topicId;
  String question;
  String answer;
  bool isKnown;
  String lastReviewed;
  Flashcard(
      {required this.id,
      required this.topicId,
      required this.question,
      required this.answer,
      this.isKnown = false,
      this.lastReviewed = ''});
}

class Question {
  String text;
  List<String> options;
  String correctAnswer;
  Question(
      {required this.text, required this.options, required this.correctAnswer});
  Map<String, dynamic> toJson() =>
      {'text': text, 'options': options, 'correctAnswer': correctAnswer};
  factory Question.fromJson(Map<String, dynamic> json) => Question(
      text: json['text'],
      options: List<String>.from(json['options']),
      correctAnswer: json['correctAnswer']);
}

class TestModel {
  String id;
  String examId;
  String title;
  List<Question> questions;
  TestModel(
      {required this.id,
      required this.examId,
      required this.title,
      required this.questions});
  Map<String, dynamic> toMap() => {
        'id': id,
        'examId': examId,
        'title': title,
        'questionsJson': jsonEncode(questions.map((q) => q.toJson()).toList())
      };
  factory TestModel.fromMap(Map<String, dynamic> map) => TestModel(
      id: map['id'],
      examId: map['examId'],
      title: map['title'],
      questions: (jsonDecode(map['questionsJson']) as List)
          .map((q) => Question.fromJson(q))
          .toList());
}

class PlanTask {
  String id;
  String examId;
  String taskDate;
  String type;
  String content;
  bool isDone;
  PlanTask(
      {required this.id,
      required this.examId,
      required this.taskDate,
      required this.type,
      required this.content,
      this.isDone = false});
}

// ==========================================
// СЕРВИС ХРАНИЛИЩА
// ==========================================
class StorageService {
  static Future<List<Exam>> loadExams() async {
    final data = await DatabaseHelper.instance.getExams();
    return data
        .map((e) => Exam(
            id: e['id'],
            subject: e['subject'],
            format: e['format'],
            date: DateTime.parse(e['date'])))
        .toList();
  }

  static Future<void> saveExam(Exam exam) async {
    await DatabaseHelper.instance.insertExam({
      'id': exam.id,
      'subject': exam.subject,
      'format': exam.format,
      'date': exam.date.toIso8601String()
    });
  }

  static Future<List<Topic>> loadTopics() async {
    final data = await DatabaseHelper.instance.getTopics();
    return data
        .map((e) => Topic(
            id: e['id'],
            examId: e['examId'],
            title: e['title'],
            description: e['description'] ?? '',
            importance: e['importance'],
            difficulty: e['difficulty']))
        .toList();
  }

  static Future<void> saveTopic(Topic topic) async {
    await DatabaseHelper.instance.insertTopic({
      'id': topic.id,
      'examId': topic.examId,
      'title': topic.title,
      'description': topic.description,
      'importance': topic.importance,
      'difficulty': topic.difficulty
    });
  }

  static Future<List<Flashcard>> loadCards() async {
    final data = await DatabaseHelper.instance.getCards();
    return data
        .map((e) => Flashcard(
            id: e['id'],
            topicId: e['topicId'],
            question: e['question'],
            answer: e['answer'],
            isKnown: e['isKnown'] == 1,
            lastReviewed: e['lastReviewed'] ?? ''))
        .toList();
  }

  static Future<void> saveCard(Flashcard card) async {
    await DatabaseHelper.instance.insertCard({
      'id': card.id,
      'topicId': card.topicId,
      'question': card.question,
      'answer': card.answer,
      'isKnown': card.isKnown ? 1 : 0,
      'lastReviewed': card.lastReviewed
    });
  }

  static Future<List<TestModel>> loadTests() async {
    final data = await DatabaseHelper.instance.getTests();
    return data.map((e) => TestModel.fromMap(e)).toList();
  }

  static Future<void> saveTest(TestModel test) async {
    await DatabaseHelper.instance.insertTest(test.toMap());
  }

  static Future<List<PlanTask>> loadPlan() async {
    final data = await DatabaseHelper.instance.getPlanTasks();
    return data
        .map((e) => PlanTask(
            id: e['id'],
            examId: e['examId'],
            taskDate: e['taskDate'],
            type: e['type'],
            content: e['content'],
            isDone: e['isDone'] == 1))
        .toList();
  }

  static Future<void> savePlan(List<PlanTask> tasks) async {
    await DatabaseHelper.instance.clearPlan();
    for (var task in tasks) {
      await DatabaseHelper.instance.insertPlanTask({
        'id': task.id,
        'examId': task.examId,
        'taskDate': task.taskDate,
        'type': task.type,
        'content': task.content,
        'isDone': task.isDone ? 1 : 0
      });
    }
  }

  static Future<void> updateTaskStatus(String id, bool isDone) async {
    await DatabaseHelper.instance.updatePlanTaskStatus(id, isDone);
  }

  static Future<void> clearAll() async =>
      await DatabaseHelper.instance.clearAll();
  static Future<void> deleteTopic(String id) async =>
      await DatabaseHelper.instance.deleteTopic(id);
  static Future<void> deleteCard(String id) async =>
      await DatabaseHelper.instance.deleteCard(id);
  static Future<void> deleteTest(String id) async =>
      await DatabaseHelper.instance.deleteTest(id);
}

// ==========================================
// ГЛАВНЫЙ ВИДЖЕТ
// ==========================================
class GwkApp extends StatelessWidget {
  const GwkApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GWK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4FACE5)),
          useMaterial3: true),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  List<Exam> exams = [];
  List<Topic> topics = [];
  List<Flashcard> cards = [];
  List<TestModel> tests = [];
  List<PlanTask> plan = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final e = await StorageService.loadExams();
    final t = await StorageService.loadTopics();
    final c = await StorageService.loadCards();
    final ts = await StorageService.loadTests();
    final p = await StorageService.loadPlan();
    setState(() {
      exams = e;
      topics = t;
      cards = c;
      tests = ts;
      plan = p;
    });
  }

  void _onMenuSelect(int index) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context);
  }

  void _exitApp() {
    if (Platform.isWindows ||
        Platform.isLinux ||
        Platform.isMacOS ||
        Platform.isAndroid ||
        Platform.isIOS) {
      exit(0);
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Главный экран "Сегодня"',
      'Экзамены',
      'Карточки',
      'Тесты',
      'Профиль',
      'Настройки'
    ];
    final screens = [
      TodayScreen(
          key: ValueKey('today_${plan.length}_${cards.length}'),
          exams: exams,
          topics: topics,
          cards: cards,
          plan: plan,
          onReload: _loadData),
      ExamsScreen(exams: exams, topics: topics, onReload: _loadData),
      CardsScreen(
          key: ValueKey(
              'cards_${cards.length}_${cards.where((c) => c.isKnown).length}'),
          cards: cards,
          topics: topics,
          exams: exams,
          onReload: _loadData),
      TestsScreen(tests: tests, exams: exams, onReload: _loadData),
      const Center(child: Text('Профиль пользователя (в разработке)')),
      SettingsScreen(onReload: _loadData),
    ];

    return Scaffold(
      appBar: AppBar(
          title: Text(titles[_selectedIndex]),
          backgroundColor: const Color(0xFF4FACE5),
          foregroundColor: Colors.black),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
                decoration: BoxDecoration(color: Color(0xFF4FACE5)),
                child: Text('GWK\nПутеводитель по знаниям',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold))),
            ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Главный экран'),
                selected: _selectedIndex == 0,
                onTap: () => _onMenuSelect(0)),
            ListTile(
                leading: const Icon(Icons.book),
                title: const Text('Экзамены'),
                selected: _selectedIndex == 1,
                onTap: () => _onMenuSelect(1)),
            ListTile(
                leading: const Icon(Icons.style),
                title: const Text('Карточки'),
                selected: _selectedIndex == 2,
                onTap: () => _onMenuSelect(2)),
            ListTile(
                leading: const Icon(Icons.quiz),
                title: const Text('Тесты'),
                selected: _selectedIndex == 3,
                onTap: () => _onMenuSelect(3)),
            ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Профиль'),
                selected: _selectedIndex == 4,
                onTap: () => _onMenuSelect(4)),
            ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Настройки'),
                selected: _selectedIndex == 5,
                onTap: () => _onMenuSelect(5)),
            const Divider(),
            ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.red),
                title: const Text('Выход', style: TextStyle(color: Colors.red)),
                onTap: _exitApp),
          ],
        ),
      ),
      body: screens[_selectedIndex],
    );
  }
}

// ==========================================
// ЭКРАН 1: СЕГОДНЯ (С КНОПКОЙ "ВЫПОЛНИТЬ ВСЁ")
// ==========================================
class TodayScreen extends StatefulWidget {
  final List<Exam> exams;
  final List<Topic> topics;
  final List<Flashcard> cards;
  final List<PlanTask> plan;
  final VoidCallback onReload;
  const TodayScreen(
      {super.key,
      required this.exams,
      required this.topics,
      required this.cards,
      required this.plan,
      required this.onReload});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late List<PlanTask> _localPlan;
  final String _todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _localPlan = List.from(widget.plan);
  }

  @override
  void didUpdateWidget(covariant TodayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Обновляем локальный список, если глобальный обновился
    if (widget.plan != oldWidget.plan) {
      setState(() {
        _localPlan = List.from(widget.plan);
      });
    }
  }

  void _generatePlan() async {
    if (widget.exams.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Сначала создайте экзамен!')));
      return;
    }

    List<PlanTask> newTasks = [];
    final today = DateTime.now();

    for (var exam in widget.exams) {
      if (exam.date.isBefore(today)) continue;
      final examTopics =
          widget.topics.where((t) => t.examId == exam.id).toList();
      if (examTopics.isEmpty) continue;

      examTopics.sort((a, b) =>
          (b.importance + b.difficulty).compareTo(a.importance + a.difficulty));

      for (int day = 0; day < 7; day++) {
        final dateStr =
            DateFormat('yyyy-MM-dd').format(today.add(Duration(days: day)));
        final topic = examTopics[day % examTopics.length];

        newTasks.add(PlanTask(
            id: '${DateTime.now().microsecondsSinceEpoch}_${day}_1',
            examId: exam.id,
            taskDate: dateStr,
            type: 'theory',
            content: 'Повторить тему: "${topic.title}"'));

        final topicCards = widget.cards
            .where((c) => c.topicId == topic.id && !c.isKnown)
            .toList();
        if (topicCards.isNotEmpty) {
          newTasks.add(PlanTask(
              id: '${DateTime.now().microsecondsSinceEpoch}_${day}_2',
              examId: exam.id,
              taskDate: dateStr,
              type: 'cards',
              content:
                  'Повторить карточки (${topicCards.length} шт.) по теме "${topic.title}"'));
        }
      }
    }

    await StorageService.savePlan(newTasks);
    widget.onReload();
    setState(() {
      _localPlan = newTasks;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Новый план на неделю сгенерирован!'),
        backgroundColor: Colors.green));
  }

  void _completeAll() async {
    final todayTasks =
        _localPlan.where((t) => t.taskDate == _todayStr).toList();
    for (var task in todayTasks) {
      if (!task.isDone) {
        await StorageService.updateTaskStatus(task.id, true);
        task.isDone = true;
      }
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Все задачи на сегодня выполнены!'),
        backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.exams.isEmpty)
      return const Center(
          child: Text('Сначала создайте экзамен во вкладке "Экзамены"',
              textAlign: TextAlign.center));
    final nextExam =
        widget.exams.reduce((a, b) => a.date.isBefore(b.date) ? a : b);
    final daysLeft = nextExam.date.difference(DateTime.now()).inDays;

    final todayTasks =
        _localPlan.where((t) => t.taskDate == _todayStr).toList();
    final allDone = todayTasks.isNotEmpty && todayTasks.every((t) => t.isDone);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('До экзамена "${nextExam.subject}": $daysLeft дн.',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: daysLeft > 0 ? (1 - (daysLeft / 30)).clamp(0.0, 1.0) : 0,
              minHeight: 12,
              backgroundColor: Colors.grey[300]),
          const Divider(height: 32),
          const Text('Задачи на сегодня:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8)),
              child: todayTasks.isEmpty
                  ? const Center(
                      child: Text(
                          'На сегодня задач нет.\nСгенерируйте новый план.'))
                  : ListView.builder(
                      itemCount: todayTasks.length,
                      itemBuilder: (context, i) {
                        final task = todayTasks[i];
                        return CheckboxListTile(
                          title: Text(task.content),
                          value: task.isDone,
                          onChanged: (val) async {
                            await StorageService.updateTaskStatus(
                                task.id, val!);
                            task.isDone = val;
                            setState(() {});
                          },
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 16),
          if (todayTasks.isNotEmpty && !allDone)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.done_all),
                label: const Text('Выполнить всё',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: _completeAll,
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green,
                    side: const BorderSide(color: Colors.green)),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FACE5),
                  foregroundColor: Colors.black),
              onPressed: _generatePlan,
              child: const Text('Сгенерировать план на неделю',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}

// ==========================================
// ЭКРАН 2: ЭКЗАМЕНЫ
// ==========================================
class ExamsScreen extends StatelessWidget {
  final List<Exam> exams;
  final List<Topic> topics;
  final VoidCallback onReload;
  const ExamsScreen(
      {super.key,
      required this.exams,
      required this.topics,
      required this.onReload});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: exams.isEmpty
          ? const Center(child: Text('Нет экзаменов. Нажмите «Добавить»'))
          : ListView.builder(
              itemCount: exams.length,
              itemBuilder: (context, i) {
                final exam = exams[i];
                final count = topics.where((t) => t.examId == exam.id).length;
                return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text(exam.subject,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${exam.format} • ${DateFormat('dd.MM.yyyy').format(exam.date)}\nТем: $count'),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => TopicsListScreen(
                                  exam: exam,
                                  topics: topics,
                                  onReload: onReload))),
                    ));
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_exam',
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (context) => const ExamFormScreen()));
          onReload();
        },
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
        backgroundColor: const Color(0xFF4FACE5),
        foregroundColor: Colors.black,
      ),
    );
  }
}

class ExamFormScreen extends StatefulWidget {
  const ExamFormScreen({super.key});
  @override
  State<ExamFormScreen> createState() => _ExamFormScreenState();
}

class _ExamFormScreenState extends State<ExamFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  DateTime? _date;
  String _format = 'Тест';

  void _save() async {
    if (_formKey.currentState!.validate() && _date != null) {
      final newExam = Exam(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          subject: _subjectCtrl.text,
          format: _format,
          date: _date!);
      await StorageService.saveExam(newExam);
      if (!mounted) return;
      Navigator.pop(context);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новый экзамен')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Предмет *', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Заполните поле' : null),
              const SizedBox(height: 16),
              InkWell(
                  onTap: () async {
                    final p = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)));
                    if (p != null) setState(() => _date = p);
                  },
                  child: InputDecorator(
                      decoration: InputDecoration(
                          labelText: 'Дата *',
                          border: const OutlineInputBorder(),
                          errorText: _date == null ? 'Выберите дату' : null),
                      child: Text(_date == null
                          ? 'Выбрать дату'
                          : DateFormat('dd.MM.yyyy').format(_date!)))),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                  value: _format,
                  decoration: const InputDecoration(
                      labelText: 'Формат экзамена',
                      border: OutlineInputBorder()),
                  items: ['Тест', 'Устный', 'Письменный']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _format = v!)),
              const Spacer(),
              SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                      onPressed: _save, child: const Text('Сохранить'))),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ЭКРАН ТЕМ (С РАЗВОРОТОМ ТЕКСТА)
// ==========================================
class TopicsListScreen extends StatefulWidget {
  final Exam exam;
  final List<Topic> topics;
  final VoidCallback onReload;
  const TopicsListScreen(
      {super.key,
      required this.exam,
      required this.topics,
      required this.onReload});
  @override
  State<TopicsListScreen> createState() => _TopicsListScreenState();
}

class _TopicsListScreenState extends State<TopicsListScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int _imp = 3;
  int _diff = 3;
  late List<Topic> _localTopics;
  Set<String> _expandedTopics = {}; // Для отслеживания развернутых тем

  @override
  void initState() {
    super.initState();
    _localTopics =
        widget.topics.where((t) => t.examId == widget.exam.id).toList();
  }

  void _addTopic() async {
    if (_titleCtrl.text.isEmpty) return;
    final newTopic = Topic(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        examId: widget.exam.id,
        title: _titleCtrl.text,
        description: _descCtrl.text,
        importance: _imp,
        difficulty: _diff);
    await StorageService.saveTopic(newTopic);
    _titleCtrl.clear();
    _descCtrl.clear();
    widget.onReload();
    setState(() {
      _localTopics.add(newTopic);
    });
  }

  void _editTopic(Topic topic) {
    final editTitleCtrl = TextEditingController(text: topic.title);
    final editDescCtrl = TextEditingController(text: topic.description);
    int editImp = topic.importance;
    int editDiff = topic.difficulty;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Редактировать тему'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: editTitleCtrl,
                    decoration: const InputDecoration(labelText: 'Название')),
                TextField(
                    controller: editDescCtrl,
                    decoration: const InputDecoration(labelText: 'Описание'),
                    maxLines: 5),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                        child: DropdownButtonFormField<int>(
                            value: editImp,
                            decoration:
                                const InputDecoration(labelText: 'Важность'),
                            items: [1, 2, 3, 4, 5]
                                .map((e) => DropdownMenuItem(
                                    value: e, child: Text('$e')))
                                .toList(),
                            onChanged: (v) =>
                                setDialogState(() => editImp = v!))),
                    const SizedBox(width: 16),
                    Expanded(
                        child: DropdownButtonFormField<int>(
                            value: editDiff,
                            decoration:
                                const InputDecoration(labelText: 'Сложность'),
                            items: [1, 2, 3, 4, 5]
                                .map((e) => DropdownMenuItem(
                                    value: e, child: Text('$e')))
                                .toList(),
                            onChanged: (v) =>
                                setDialogState(() => editDiff = v!))),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена')),
            ElevatedButton(
              onPressed: () async {
                final updatedTopic = Topic(
                    id: topic.id,
                    examId: topic.examId,
                    title: editTitleCtrl.text,
                    description: editDescCtrl.text,
                    importance: editImp,
                    difficulty: editDiff);
                await StorageService.saveTopic(updatedTopic);
                widget.onReload();
                setState(() {
                  _localTopics = _localTopics
                      .map((t) => t.id == topic.id ? updatedTopic : t)
                      .toList();
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteTopic(Topic topic) async {
    await StorageService.deleteTopic(topic.id);
    widget.onReload();
    setState(() {
      _localTopics.removeWhere((t) => t.id == topic.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Темы: ${widget.exam.subject}')),
      body: Column(
        children: [
          Expanded(
            child: _localTopics.isEmpty
                ? const Center(child: Text('Нет тем. Добавьте первую ниже.'))
                : ListView.builder(
                    itemCount: _localTopics.length,
                    itemBuilder: (context, i) {
                      final topic = _localTopics[i];
                      final isExpanded = _expandedTopics.contains(topic.id);
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                      child: Text(topic.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16))),
                                  Row(
                                    children: [
                                      IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.blue),
                                          onPressed: () => _editTopic(topic)),
                                      IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () => _deleteTopic(topic)),
                                    ],
                                  )
                                ],
                              ),
                              const SizedBox(height: 4),
                              if (topic.description.isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      topic.description,
                                      maxLines: isExpanded ? null : 2,
                                      overflow: isExpanded
                                          ? TextOverflow.visible
                                          : TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey),
                                    ),
                                    if (topic.description.length >
                                        50) // Примерная проверка на длинный текст
                                      TextButton(
                                        style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(50, 20)),
                                        onPressed: () {
                                          setState(() {
                                            if (isExpanded) {
                                              _expandedTopics.remove(topic.id);
                                            } else {
                                              _expandedTopics.add(topic.id);
                                            }
                                          });
                                        },
                                        child: Text(
                                            isExpanded
                                                ? 'Свернуть'
                                                : 'Развернуть',
                                            style: const TextStyle(
                                                color: Colors.blue)),
                                      ),
                                  ],
                                ),
                              const SizedBox(height: 8),
                              Text(
                                  'Важность: ${topic.importance} | Сложность: ${topic.difficulty}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.grey[100],
                border: const Border(top: BorderSide(color: Colors.grey))),
            child: Column(
              children: [
                const Text('Добавить новую тему',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Название темы',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Описание (можно писать много)',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder())),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                        child: DropdownButtonFormField<int>(
                            value: _imp,
                            decoration:
                                const InputDecoration(labelText: 'Важность'),
                            items: [1, 2, 3, 4, 5]
                                .map((e) => DropdownMenuItem(
                                    value: e, child: Text('$e')))
                                .toList(),
                            onChanged: (v) => setState(() => _imp = v!))),
                    const SizedBox(width: 16),
                    Expanded(
                        child: DropdownButtonFormField<int>(
                            value: _diff,
                            decoration:
                                const InputDecoration(labelText: 'Сложность'),
                            items: [1, 2, 3, 4, 5]
                                .map((e) => DropdownMenuItem(
                                    value: e, child: Text('$e')))
                                .toList(),
                            onChanged: (v) => setState(() => _diff = v!))),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4FACE5),
                            foregroundColor: Colors.black),
                        onPressed: _addTopic,
                        child: const Text('Добавить тему'))),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ==========================================
// ЭКРАН 3: КАРТОЧКИ
// ==========================================
class CardsScreen extends StatefulWidget {
  final List<Flashcard> cards;
  final List<Topic> topics;
  final List<Exam> exams;
  final VoidCallback onReload;
  const CardsScreen(
      {super.key,
      required this.cards,
      required this.topics,
      required this.exams,
      required this.onReload});
  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  late List<Flashcard> _localCards;

  @override
  void initState() {
    super.initState();
    _localCards = List.from(widget.cards);
  }

  @override
  void didUpdateWidget(covariant CardsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cards != oldWidget.cards) {
      setState(() {
        _localCards = List.from(widget.cards);
      });
    }
  }

  // Принудительное обновление после прохождения
  void _refreshList() {
    widget.onReload();
    setState(() {
      _localCards = List.from(widget.cards);
    });
  }

  void _startReview() {
    if (_localCards.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Что повторяем?'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                  leading: const Icon(Icons.all_inclusive),
                  title: const Text('Все карточки'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                                cards: _localCards,
                                title: 'Все карточки',
                                onReload: _refreshList)));
                  }),
              const Divider(),
              ...widget.exams.map((exam) {
                final examTopicIds = widget.topics
                    .where((t) => t.examId == exam.id)
                    .map((t) => t.id)
                    .toSet();
                final examCards = _localCards
                    .where((c) => examTopicIds.contains(c.topicId))
                    .toList();
                if (examCards.isEmpty) return const SizedBox.shrink();
                return ListTile(
                    leading: const Icon(Icons.book),
                    title: Text('Экзамен: ${exam.subject}'),
                    subtitle: Text('${examCards.length} карточек'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ReviewScreen(
                                  cards: examCards,
                                  title: 'Экзамен: ${exam.subject}',
                                  onReload: _refreshList)));
                    });
              }),
              const Divider(),
              ...widget.topics.map((topic) {
                final topicCards =
                    _localCards.where((c) => c.topicId == topic.id).toList();
                if (topicCards.isEmpty) return const SizedBox.shrink();
                return ListTile(
                    leading: const Icon(Icons.topic),
                    title: Text('Тема: ${topic.title}'),
                    subtitle: Text('${topicCards.length} карточек'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ReviewScreen(
                                  cards: topicCards,
                                  title: 'Тема: ${topic.title}',
                                  onReload: _refreshList)));
                    });
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _editCard(Flashcard card) {
    final qCtrl = TextEditingController(text: card.question);
    final aCtrl = TextEditingController(text: card.answer);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать карточку'),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: qCtrl,
              decoration: const InputDecoration(labelText: 'Вопрос')),
          TextField(
              controller: aCtrl,
              decoration: const InputDecoration(labelText: 'Ответ'))
        ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () async {
              final updatedCard = Flashcard(
                  id: card.id,
                  topicId: card.topicId,
                  question: qCtrl.text,
                  answer: aCtrl.text,
                  isKnown: card.isKnown,
                  lastReviewed: card.lastReviewed);
              await StorageService.saveCard(updatedCard);
              widget.onReload();
              setState(() {
                _localCards = _localCards
                    .map((c) => c.id == card.id ? updatedCard : c)
                    .toList();
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _deleteCard(Flashcard card) async {
    await StorageService.deleteCard(card.id);
    widget.onReload();
    setState(() {
      _localCards.removeWhere((c) => c.id == card.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalCards = _localCards.length;
    final knownCards = _localCards.where((c) => c.isKnown).length;
    final progress = totalCards == 0 ? 0.0 : knownCards / totalCards;

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                border: const Border(bottom: BorderSide(color: Colors.blue))),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Общий прогресс изучения:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('$knownCards / $totalCards',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.grey[300],
                    color: Colors.green),
                const SizedBox(height: 8),
                ...widget.exams.map((exam) {
                  final examTopicIds = widget.topics
                      .where((t) => t.examId == exam.id)
                      .map((t) => t.id)
                      .toSet();
                  final examCards = _localCards
                      .where((c) => examTopicIds.contains(c.topicId))
                      .toList();
                  if (examCards.isEmpty) return const SizedBox.shrink();
                  final examKnown = examCards.where((c) => c.isKnown).length;
                  final examProgress =
                      examCards.isEmpty ? 0.0 : examKnown / examCards.length;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text('${exam.subject}:',
                                style: const TextStyle(fontSize: 12))),
                        SizedBox(
                            width: 100,
                            child: LinearProgressIndicator(
                                value: examProgress,
                                minHeight: 6,
                                backgroundColor: Colors.grey[300],
                                color: Colors.green)),
                        const SizedBox(width: 8),
                        Text('$examKnown/${examCards.length}',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: _localCards.isEmpty
                ? const Center(child: Text('Нет карточек. Создайте первую!'))
                : ListView.builder(
                    itemCount: _localCards.length,
                    itemBuilder: (context, i) => Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(_localCards[i].question,
                            style: TextStyle(
                                decoration: _localCards[i].isKnown
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: _localCards[i].isKnown
                                    ? Colors.grey
                                    : null)),
                        subtitle: Text('Ответ: ${_localCards[i].answer}'),
                        trailing:
                            Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editCard(_localCards[i])),
                          IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteCard(_localCards[i]))
                        ]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FloatingActionButton.extended(
              heroTag: 'review',
              onPressed: _startReview,
              label: const Text('Повторить'),
              icon: const Icon(Icons.play_arrow),
              backgroundColor: Colors.green),
          const SizedBox(width: 16),
          FloatingActionButton.extended(
            heroTag: 'add',
            onPressed: () async {
              if (widget.topics.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Сначала создайте экзамен и темы!')));
                return;
              }
              final newCard = await Navigator.push<Flashcard>(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CardFormScreen()));
              if (newCard != null) {
                setState(() {
                  _localCards.add(newCard);
                });
                widget.onReload();
              }
            },
            label: const Text('Добавить'),
            icon: const Icon(Icons.add),
            backgroundColor: const Color(0xFF4FACE5),
            foregroundColor: Colors.black,
          ),
        ],
      ),
    );
  }
}

class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key});
  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _qCtrl = TextEditingController();
  final _aCtrl = TextEditingController();
  String? _topicId;
  List<Topic> _topics = [];

  @override
  void initState() {
    super.initState();
    StorageService.loadTopics().then((val) => setState(() {
          _topics = val;
          if (val.isNotEmpty) _topicId = val.first.id;
        }));
  }

  void _save() async {
    if (_qCtrl.text.isEmpty || _aCtrl.text.isEmpty || _topics.isEmpty) return;
    final newCard = Flashcard(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        topicId: _topicId!,
        question: _qCtrl.text,
        answer: _aCtrl.text);
    await StorageService.saveCard(newCard);
    if (!mounted) return;
    Navigator.pop(context, newCard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая карточка')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
                value: _topicId,
                decoration: const InputDecoration(
                    labelText: 'Тема', border: OutlineInputBorder()),
                items: _topics
                    .map((t) =>
                        DropdownMenuItem(value: t.id, child: Text(t.title)))
                    .toList(),
                onChanged: (v) => setState(() => _topicId = v)),
            const SizedBox(height: 16),
            TextField(
                controller: _qCtrl,
                decoration: const InputDecoration(
                    labelText: 'Вопрос', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(
                controller: _aCtrl,
                decoration: const InputDecoration(
                    labelText: 'Ответ', border: OutlineInputBorder())),
            const SizedBox(height: 32),
            SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                    onPressed: _save, child: const Text('Сохранить'))),
          ],
        ),
      ),
    );
  }
}

class ReviewScreen extends StatefulWidget {
  final List<Flashcard> cards;
  final String title;
  final VoidCallback onReload;
  const ReviewScreen(
      {super.key,
      required this.cards,
      required this.title,
      required this.onReload});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _index = 0;
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    if (_index >= widget.cards.length) {
      widget.onReload(); // Мгновенное обновление шкалы на экране карточек
      return Scaffold(
          appBar: AppBar(title: const Text('Готово')),
          body: const Center(child: Text('Повторение завершено!')));
    }
    final card = widget.cards[_index];

    return Scaffold(
      appBar: AppBar(
          title: Text('Повторение ${_index + 1} / ${widget.cards.length}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(widget.title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            const SizedBox(height: 16),
            Card(
                elevation: 4,
                child: Container(
                    height: 200,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(16),
                    child: Text(card.question,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center))),
            const SizedBox(height: 16),
            if (_showAnswer)
              Text(card.answer,
                  style: const TextStyle(fontSize: 18, color: Colors.blue),
                  textAlign: TextAlign.center),
            const Spacer(),
            if (!_showAnswer)
              SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                      onPressed: () => setState(() => _showAnswer = true),
                      child: const Text('Показать ответ')))
            else
              Row(
                children: [
                  Expanded(
                      child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red),
                              onPressed: () => _next(false),
                              child: const Text('Не знаю',
                                  style: TextStyle(color: Colors.white))))),
                  const SizedBox(width: 16),
                  Expanded(
                      child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                              onPressed: () => _next(true),
                              child: const Text('Знаю',
                                  style: TextStyle(color: Colors.white))))),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _next(bool isKnown) async {
    final card = widget.cards[_index];
    final updatedCard = Flashcard(
        id: card.id,
        topicId: card.topicId,
        question: card.question,
        answer: card.answer,
        isKnown: isKnown,
        lastReviewed: DateTime.now().toIso8601String());
    await StorageService.saveCard(updatedCard);

    setState(() {
      _showAnswer = false;
      _index++;
    });
  }
}

// ==========================================
// ЭКРАН 4: ТЕСТЫ
// ==========================================
class TestsScreen extends StatefulWidget {
  final List<TestModel> tests;
  final List<Exam> exams;
  final VoidCallback onReload;
  const TestsScreen(
      {super.key,
      required this.tests,
      required this.exams,
      required this.onReload});
  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  late List<TestModel> _localTests;

  @override
  void initState() {
    super.initState();
    _localTests = List.from(widget.tests);
  }

  void _deleteTest(TestModel test) async {
    await StorageService.deleteTest(test.id);
    widget.onReload();
    setState(() {
      _localTests.removeWhere((t) => t.id == test.id);
    });
  }

  void _editTest(TestModel test) {
    Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    TestFormScreen(exams: widget.exams, existingTest: test)))
        .then((updatedTest) {
      if (updatedTest != null && updatedTest is TestModel) {
        widget.onReload();
        setState(() {
          final index = _localTests.indexWhere((t) => t.id == test.id);
          if (index != -1) {
            _localTests[index] = updatedTest;
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _localTests.isEmpty
          ? const Center(child: Text('Нет тестов. Нажмите «Добавить»'))
          : ListView.builder(
              itemCount: _localTests.length,
              itemBuilder: (context, i) {
                final test = _localTests[i];
                final exam = widget.exams.firstWhere((e) => e.id == test.examId,
                    orElse: () => widget.exams.first);
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(test.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'Экзамен: ${exam.subject} • Вопросов: ${test.questions.length}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editTest(test)),
                        IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteTest(test)),
                        const SizedBox(width: 8),
                        ElevatedButton(
                            onPressed: () {
                              if (test.questions.isEmpty) return;
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => TestRunScreen(
                                          questions: test.questions,
                                          title: test.title)));
                            },
                            child: const Text('Начать')),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_test',
        onPressed: () async {
          if (widget.exams.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Сначала создайте экзамен!')));
            return;
          }
          final newTest = await Navigator.push<TestModel>(
              context,
              MaterialPageRoute(
                  builder: (context) => TestFormScreen(exams: widget.exams)));
          if (newTest != null) {
            setState(() {
              _localTests.add(newTest);
            });
            widget.onReload();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
        backgroundColor: const Color(0xFF4FACE5),
        foregroundColor: Colors.black,
      ),
    );
  }
}

class TestFormScreen extends StatefulWidget {
  final List<Exam> exams;
  final TestModel? existingTest;
  const TestFormScreen({super.key, required this.exams, this.existingTest});
  @override
  State<TestFormScreen> createState() => _TestFormScreenState();
}

class _TestFormScreenState extends State<TestFormScreen> {
  final _titleCtrl = TextEditingController();
  String? _examId;
  List<Question> _questions = [];

  @override
  void initState() {
    super.initState();
    if (widget.existingTest != null) {
      _titleCtrl.text = widget.existingTest!.title;
      _examId = widget.existingTest!.examId;
      _questions = List.from(widget.existingTest!.questions);
    } else {
      if (widget.exams.isNotEmpty) _examId = widget.exams.first.id;
    }
  }

  void _addQuestionDialog() {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();
    final bCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    final dCtrl = TextEditingController();
    String correct = 'A';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Новый вопрос'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: qCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Текст вопроса')),
                TextField(
                    controller: aCtrl,
                    decoration: const InputDecoration(labelText: 'Вариант А')),
                TextField(
                    controller: bCtrl,
                    decoration: const InputDecoration(labelText: 'Вариант Б')),
                TextField(
                    controller: cCtrl,
                    decoration: const InputDecoration(labelText: 'Вариант В')),
                TextField(
                    controller: dCtrl,
                    decoration: const InputDecoration(labelText: 'Вариант Г')),
                DropdownButtonFormField<String>(
                    value: correct,
                    decoration:
                        const InputDecoration(labelText: 'Правильный ответ'),
                    items: ['A', 'Б', 'В', 'Г']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => correct = v!)),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена')),
            ElevatedButton(
              onPressed: () {
                if (qCtrl.text.isNotEmpty && aCtrl.text.isNotEmpty) {
                  String correctText = correct == 'A'
                      ? aCtrl.text
                      : correct == 'Б'
                          ? bCtrl.text
                          : correct == 'В'
                              ? cCtrl.text
                              : dCtrl.text;
                  setState(() {
                    _questions.add(Question(
                        text: qCtrl.text,
                        options: [
                          aCtrl.text,
                          bCtrl.text,
                          cCtrl.text,
                          dCtrl.text
                        ],
                        correctAnswer: correctText));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Добавить'),
            ),
          ],
        ),
      ),
    );
  }

  void _save() async {
    if (_titleCtrl.text.isEmpty || _examId == null || _questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Заполните название и добавьте хотя бы 1 вопрос')));
      return;
    }

    if (widget.existingTest != null) {
      final updatedTest = TestModel(
          id: widget.existingTest!.id,
          examId: _examId!,
          title: _titleCtrl.text,
          questions: _questions);
      await StorageService.saveTest(updatedTest);
      if (!mounted) return;
      Navigator.pop(context, updatedTest);
    } else {
      final newTest = TestModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          examId: _examId!,
          title: _titleCtrl.text,
          questions: _questions);
      await StorageService.saveTest(newTest);
      if (!mounted) return;
      Navigator.pop(context, newTest);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.existingTest != null
              ? 'Редактировать тест'
              : 'Новый тест')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                    labelText: 'Название теста', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
                value: _examId,
                decoration: const InputDecoration(
                    labelText: 'Экзамен', border: OutlineInputBorder()),
                items: widget.exams
                    .map((e) =>
                        DropdownMenuItem(value: e.id, child: Text(e.subject)))
                    .toList(),
                onChanged: (v) => setState(() => _examId = v)),
            const SizedBox(height: 16),
            Expanded(
                child: _questions.isEmpty
                    ? const Center(child: Text('Добавьте вопросы'))
                    : ListView.builder(
                        itemCount: _questions.length,
                        itemBuilder: (context, i) => Card(
                            child: ListTile(
                                title: Text(_questions[i].text),
                                subtitle: Text(
                                    'Правильный ответ: ${_questions[i].correctAnswer}'),
                                trailing: IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => setState(
                                        () => _questions.removeAt(i))))))),
            Row(children: [
              Expanded(
                  child: OutlinedButton.icon(
                      onPressed: _addQuestionDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить вопрос'))),
              const SizedBox(width: 16),
              Expanded(
                  child: ElevatedButton(
                      onPressed: _save, child: const Text('Сохранить тест')))
            ]),
          ],
        ),
      ),
    );
  }
}

class TestRunScreen extends StatefulWidget {
  final List<Question> questions;
  final String title;
  const TestRunScreen(
      {super.key, required this.questions, required this.title});
  @override
  State<TestRunScreen> createState() => _TestRunScreenState();
}

class _TestRunScreenState extends State<TestRunScreen> {
  int _index = 0;
  final Map<int, String> _answers = {};

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_index];
    return Scaffold(
      appBar: AppBar(title: Text('Тест: ${widget.title}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Вопрос ${_index + 1} из ${widget.questions.length}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(q.text,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ...q.options.map((opt) => RadioListTile<String>(
                title: Text(opt),
                value: opt,
                groupValue: _answers[_index],
                onChanged: (val) => setState(() => _answers[_index] = val!))),
            const Spacer(),
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: _answers[_index] == null
                        ? null
                        : () {
                            if (_index < widget.questions.length - 1)
                              setState(() => _index++);
                            else
                              _finish();
                          },
                    child: Text(_index < widget.questions.length - 1
                        ? 'Далее'
                        : 'Завершить'))),
          ],
        ),
      ),
    );
  }

  void _finish() {
    int correct = 0;
    List<Question> errors = [];
    for (int i = 0; i < widget.questions.length; i++) {
      if (_answers[i] == widget.questions[i].correctAnswer)
        correct++;
      else
        errors.add(widget.questions[i]);
    }
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => ResultScreen(
                score: correct,
                total: widget.questions.length,
                errors: errors)));
  }
}

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final List<Question> errors;
  const ResultScreen(
      {super.key,
      required this.score,
      required this.total,
      required this.errors});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Результат')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Балл: $score из $total (${(score / total * 100).round()}%)',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Работа над ошибками:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
                child: errors.isEmpty
                    ? const Center(
                        child: Text('Ошибок нет — отличный результат!',
                            style: TextStyle(color: Colors.green)))
                    : ListView.builder(
                        itemCount: errors.length,
                        itemBuilder: (context, i) => Card(
                            color: Colors.red[50],
                            child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(errors[i].text,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(
                                          'Правильный ответ: ${errors[i].correctAnswer}',
                                          style: const TextStyle(
                                              color: Colors.green))
                                    ]))))),
            if (errors.isNotEmpty) ...[
              SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF2994A),
                          foregroundColor: Colors.black),
                      onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => TestRunScreen(
                                  questions: errors,
                                  title: 'Работа над ошибками'))),
                      child: const Text('Пройти тест заново (только ошибки)',
                          style: TextStyle(fontWeight: FontWeight.bold)))),
              const SizedBox(height: 16),
            ],
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('К тестам'))),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// ЭКРАН 5: НАСТРОЙКИ
// ==========================================
class SettingsScreen extends StatelessWidget {
  final VoidCallback onReload;
  const SettingsScreen({super.key, required this.onReload});

  void _clearData(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить все данные?'),
        content: const Text(
            'Все экзамены, темы, карточки, тесты и планы будут безвозвратно удалены.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await StorageService.clearAll();
              if (!context.mounted) return;
              Navigator.pop(context);
              onReload();
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Все данные удалены')));
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('О приложении'),
            subtitle:
                Text('GWK — Путеводитель по знаниям\nВерсия 1.0.0 (MVP)')),
        const Divider(),
        ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Очистить все данные',
                style: TextStyle(color: Colors.red)),
            subtitle: const Text('Сброс приложения до заводских настроек'),
            onTap: () => _clearData(context)),
        const ListTile(
            leading: Icon(Icons.security),
            title: Text('Конфиденциальность'),
            subtitle: Text(
                'Все данные хранятся локально в базе данных SQLite на вашем компьютере.')),
      ],
    );
  }
}
