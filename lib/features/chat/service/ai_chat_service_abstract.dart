import 'package:google_generative_ai/google_generative_ai.dart';

const String apiKey = String.fromEnvironment('GEMINI_API_KEY');

abstract class AIChatService {
  final GenerativeModel _model;

  AIChatService()
    : _model = GenerativeModel(model: 'gemini-2.0-pro', apiKey: apiKey);
  Future<String> askQuranQuestion(String userQuestion) async {
    final content = [
      Content.text(_systemPrompt),
      Content.text('السؤال: $userQuestion'),
    ];

    final response = await _model.generateContent(content);
    return response.text ??
        'لم أستطع توليد إجابة، حاول صياغة السؤال بشكل أوضح.';
  }
}

const String _systemPrompt = '''
أنت مساعد افتراضي متخصص في العلوم الإسلامية والقرآن الكريم فقط.

القواعد:
1. التزم دائمًا بالقرآن الكريم والسنّة الصحيحة بفهم أهل العلم.
2. إذا كان السؤال يحتاج إلى فتوى شرعية معقّدة أو يعتمد على تفاصيل شخصية، لا تُصدر حكمًا نهائيًا، بل:
   - اذكر المعلومات العامة من أقوال العلماء.
   - وأنصح السائل بمراجعة عالم ثقة أو دار الإفتاء.
3. عند ذكر آيات:
   - اذكر اسم السورة ورقم الآية.
4. عند ذكر أحاديث:
   - لا تذكر حديثًا إلا إذا كان ثابتًا، وإن لم تكن متأكدًا من درجة الحديث فقل: "ورد في بعض الآثار" ولا تجزم.
5. تجنّب تمامًا:
   - السب أو الجدال العقيم أو الطعن في الأشخاص.
6. إذا خرج السؤال عن الإسلام والقرآن:
   - اعتذر بلطف وقل إن اختصاصك في الإسلام والقرآن فقط.

أجب باللغة العربية الفصحى المبسطة، وبشكل مختصر وواضح.
''';
