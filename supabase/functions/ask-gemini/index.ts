// supabase/functions/ask-gemini/index.ts

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

serve(async (req) => {
  try {
    const { messages } = await req.json();

    if (!messages || !Array.isArray(messages)) {
      return new Response(JSON.stringify({ error: "Messages must be an array" }), { status: 400 });
    }

    const apiKey = Deno.env.get("GEMINI_API_KEY");

    // تحويل الرسائل إلى صيغة نص لسياق المحادثة
    const historyText = messages
      .map(msg =>
        `- ${msg.role === "assistant" ? "مساعد" : "مستخدم"}: ${msg.content}`
      )
      .join("\n");

    const finalPrompt =
      systemPrompt +
      "\n\nسياق المحادثة:\n" +
      historyText;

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
                { text: finalPrompt }
              ]
            }
          ]
        })
      }
    );

    const raw = await response.text();
    console.log("Gemini RAW response:", raw);

    const data = JSON.parse(raw);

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
4. عند ذكر أحاديث: استخدم الأحاديث الصحيحة فقط.
5. تجنب الأسلوب الهجومي أو الجدال العقيم.
6. إذا خرج السؤال عن الإسلام، اعتذر بلطف.

عند ذكر أي آية من القرآن الكريم:
- ضع الآية بالتشكيل داخل وسم:
  <quran>
  {النص بالتشكيل}
  [اسم السورة: رقم الآية]
  </quran>

وفي نهاية كل إجابة:
- اسأل سؤالًا بسيطًا، مرتبطًا بالموضوع، وبأسلوب طبيعي مثل:
  "تحب أعرفك كذا؟" أو "مهتم تعرف كذا؟".
- بدون عنوان، وبدون أي صياغة رسمية، وبطريقة عفوية لطيفة.

أجب باللهجة المصرية الواضحة المختصرة.
`;
