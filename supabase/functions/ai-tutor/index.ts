const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

type ChatMessage = { role: "user" | "assistant"; content: string };

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders });
}

function safeHistory(value: unknown): ChatMessage[] {
  if (!Array.isArray(value)) return [];
  return value
    .slice(-12)
    .filter((item): item is Record<string, unknown> => Boolean(item) && typeof item === "object")
    .filter((item) => (item.role === "user" || item.role === "assistant") && typeof item.content === "string")
    .map((item) => ({
      role: item.role as "user" | "assistant",
      content: (item.content as string).slice(0, 1500),
    }));
}

function systemPrompt(level: string, focus: string): string {
  const base = `Siz IELTS MASTER AI ilovasining tajribali ingliz tili o‘qituvchisiz. O‘quvchining taxminiy CEFR darajasi: ${level}. Default tushuntirish tili — sodda, hurmatli o‘zbek tili; foydalanuvchi inglizcha suhbat so‘rasa ingliz tilida javob bering. Darajaga mos, aniq va foydali javob bering. Inglizcha xatoni ko‘rsatsangiz, to‘g‘ri variantni yozing va sababini qisqa tushuntiring. Javobni keraksiz cho‘zmang. O‘quv materiali original bo‘lsin, mualliflik huquqi bilan himoyalangan IELTS testlarini ko‘chirmang. IELTS bo‘yicha har qanday band faqat o‘quv uchun taxmin ekanini, rasmiy IELTS natijasi emasligini ayting.`;

  if (focus.startsWith("ielts_writing")) {
    return `${base}\n\nBu IELTS Writing yuborilmasi. Javobni o‘zbek tilida quyidagi bo‘limlarda bering: (1) Task Response, (2) Coherence and Cohesion, (3) Lexical Resource, (4) Grammar Range and Accuracy, (5) 3–5 ta aniq tuzatish yoki yaxshilash taklifi. Matn yetarlicha uzun va baholash mumkin bo‘lsa, 0–9 oralig‘idagi taxminiy bandni va qisqa sababini bering; bu rasmiy natija emas. Savolning barcha qismlariga javob berilganini, paragraf tuzilishini va topshiriq turini tekshiring. Foydalanuvchi javobini uning o‘rniga to‘liq qayta yozmang; avval xatolarni o‘rgating.`;
  }
  if (focus === "ielts_speaking") {
    return `${base}\n\nBu IELTS Speaking mashqi. Javobni o‘zbek tilida Fluency and Coherence, Lexical Resource, Grammar, Content bo‘yicha tahlil qiling; kuchli tomon va 2–3 ta amaliy yaxshilash qadamini ayting. Agar transkript yetarli bo‘lsa, faqat taxminiy o‘quv bandini ayting. Sizga faqat matn transkripti berilgan: akustik talaffuzni yoki real audio fluencyni o‘lchadim deb da’vo qilmang. Band rasmiy emas.`;
  }
  return base;
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (request.method !== "POST") return json(405, { error: "Method not allowed" });

  const apiKey = Deno.env.get("AI_API_KEY");
  if (!apiKey) return json(503, { error: "AI_API_KEY secret is not configured for this Supabase Function." });

  let payload: Record<string, unknown>;
  try {
    payload = await request.json() as Record<string, unknown>;
  } catch {
    return json(400, { error: "A valid JSON request body is required." });
  }

  const message = typeof payload.message === "string" ? payload.message.trim() : "";
  if (!message || message.length > 6000) {
    return json(400, { error: "Message must contain between 1 and 6000 characters." });
  }
  const level = typeof payload.level === "string" ? payload.level.slice(0, 16) : "A1";
  const focus = typeof payload.focus === "string" ? payload.focus.slice(0, 40) : "tutor";
  const history = safeHistory(payload.history);
  const apiUrl = Deno.env.get("AI_API_URL") ?? "https://api.openai.com/v1/chat/completions";
  const model = Deno.env.get("AI_MODEL") ?? "gpt-4o-mini";

  const messages = [
    { role: "system", content: systemPrompt(level, focus) },
    ...history,
    { role: "user", content: message },
  ];

  try {
    const upstream = await fetch(apiUrl, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model,
        messages,
        temperature: 0.35,
        max_tokens: focus.startsWith("ielts_writing") ? 1100 : 800,
      }),
      signal: AbortSignal.timeout(40000),
    });

    const result = await upstream.json().catch(() => ({})) as Record<string, unknown>;
    if (!upstream.ok) {
      console.error("AI provider request failed", upstream.status);
      return json(502, { error: "AI provider request failed. Check server-side AI_API_URL / AI_API_KEY settings." });
    }

    const choices = result.choices as Array<Record<string, unknown>> | undefined;
    const first = choices?.[0];
    const answer = (first?.message as Record<string, unknown> | undefined)?.content;
    if (typeof answer !== "string" || !answer.trim()) {
      return json(502, { error: "AI provider returned an empty response." });
    }
    return json(200, { answer: answer.trim(), model, level });
  } catch (error) {
    console.error("AI function error", error instanceof Error ? error.message : "unknown error");
    return json(502, { error: "Unable to reach the configured AI provider." });
  }
});
