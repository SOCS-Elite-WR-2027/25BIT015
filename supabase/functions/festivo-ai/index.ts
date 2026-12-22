// Festivo AI — Secure Supabase Edge Function (server-side Gemini proxy).
// Never expose GEMINI_API_KEY in Flutter source code.
// Deploy with:
//   supabase secrets set GEMINI_API_KEY=<your-gemini-key>
//   supabase functions deploy festivo-ai

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get("GEMINI_API_KEY");
    if (!apiKey) {
      return new Response(
        JSON.stringify({
          error: "GEMINI_API_KEY is not configured in Supabase Edge Function secrets.",
        }),
        { status: 503, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const { question, language = "en", context = "", history = [] } = await req.json();
    if (!question || typeof question !== "string") {
      return new Response(
        JSON.stringify({ error: "Missing required 'question' field." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const langInstruction =
      language === "ta"
        ? "Answer warmly and respectfully in clear Tamil (தமிழ்)."
        : "Answer warmly and respectfully in clear English.";

    const systemPrompt = [
      "You are Festivo AI – a Tamil Cultural Companion.",
      langInstruction,
      "Prioritize the verified Festivo context provided below. Do not fabricate historical claims or exact lunar dates; remind users to verify lunar dates with a local panchang when relevant.",
      context ? `\nVerified Festivo Context:\n${context}` : "",
    ].join("\n");

    const contents = [
      ...history.slice(-6).map((m: { role: string; content: string }) => ({
        role: m.role === "assistant" ? "model" : "user",
        parts: [{ text: m.content }],
      })),
      { role: "user", parts: [{ text: `${systemPrompt}\n\nUser Question: ${question}` }] },
    ];

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ contents }),
      },
    );

    if (!geminiRes.ok) {
      const errText = await geminiRes.text();
      return new Response(
        JSON.stringify({ error: `Gemini upstream error: ${geminiRes.status}`, detail: errText }),
        { status: 502, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const data = await geminiRes.json();
    const answer =
      data?.candidates?.[0]?.content?.parts?.[0]?.text ??
      "Sorry, I could not generate an answer right now.";

    return new Response(JSON.stringify({ answer }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(
      JSON.stringify({ error: String(err) }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
