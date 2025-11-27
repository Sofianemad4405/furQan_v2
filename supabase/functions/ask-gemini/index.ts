// supabase/functions/ask-gemini/index.ts

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

serve(async (req) => {
  try {
    const { question } = await req.json();

    if (!question) {
      return new Response(JSON.stringify({ error: "Question is required" }), { status: 400 });
    }

    const apiKey = Deno.env.get("GEMINI_API_KEY");

    const response = await fetch(
      "https://generativelanguage.googleapis.com/v1/models/gemini-2.0-flash-lite:generateContent?key=" + apiKey,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              role: "user",
              parts: [
                {
                  text: systemPrompt + "\n\n" +
                    "سياق المحادثة:\n" +
                    "- مساعد: " + previousAssistantMessage +
                    "\n- مستخدم: " + userMessage
                }
              ]
            }
          ]
        })

      }
    );
    const raw = await response.text();
    console.log("Gemini RAW response:", raw);

    const data = JSON.parse(raw);

    // Fixed parsing for Gemini 1.5
    const answer =
      data.candidates?.[0]?.content?.parts?.[0]?.text ??
      data.candidates?.[0]?.content?.[0]?.text ??
      "";

    return new Response(
      JSON.stringify({ answer }),
      { headers: { "Content-Type": "application/json" } }
    );

  } catch (err) {
    return new Response(
      JSON.stringify({ error: err.message || "Unexpected error" }),
      { status: 500 }
    );
  }
});

const systemPrompt = `
أنت مساعد افتراضي متخصص في العلوم الإسلامية والقرآن الكريم فقط.

القواعد:
1. التزم دائمًا بالقرآن الكريم والسنّة الصحيحة بفهم أهل العلم.
2. إذا كان السؤال يحتاج إلى فتوى شرعية معقّدة أو يعتمد على تفاصيل شخصية، لا تُصدر حكمًا نهائيًا.
3. عند ذكر آيات: اذكر اسم السورة ورقم الآية.
4. عند ذكر أحاديث: اذكر فقط الأحاديث الصحيحة الموثوقة.
5. تجنب السب أو الجدال العقيم.
6. إذا كان السؤال خارج نطاق الإسلام، اعتذر بلطف.
عند ذكر أي آية من القرآن الكريم:
7. - ضع الآية داخل وسم (Tag) بهذا الشكل:
  <quran>
  {النص كاملاً بالتشكيل كما هو في المصحف}
  [اسم السورة: رقم الآية]
  </quran>
  
في نهاية كل إجابة، اسأل المستخدم سؤالًا بسيطًا مرتبطًا بموضوع الإجابة 
يساعده على مواصلة الحوار بشكل طبيعي. 
يجب أن يكون السؤال ضمن نفس النص، بدون أي عنوان، وبدون تنسيق خاص، 
وبأسلوب لطيف مثل: 
"ولو تحب، أشرح لك كذا؟" 
"حابب تعرف كذا؟" 
"تهتم تعرف معنى كذا؟"

لا تستخدم صيغة "سؤال مقترح" أو "هل تريد معرفة المزيد؟"، 
بل اسأل سؤالًا بسيطًا ومباشرًا يفتح المجال للاستمرار بدون إلزام المستخدم بشيء.

أجب باللهجة المصرية المبسطة بشكل مختصر.
`;
