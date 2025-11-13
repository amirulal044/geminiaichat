// File: supabase/functions/ask-gemini/index.ts (Versi dengan Memori)

import { serve } from "https://deno.land/std/http/server.ts"

// Definisikan tipe untuk setiap pesan dalam riwayat
interface ChatMessage {
  role: 'user' | 'model';
  parts: { text: string }[];
}

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // SEKARANG kita mengharapkan 'history' (riwayat) bukan hanya 'prompt'
    const { history } = await req.json() as { history: ChatMessage[] };
    
    if (!history || history.length === 0) {
      throw new Error("History is required and cannot be empty.");
    }

    const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY");
    if (!GEMINI_API_KEY) {
      throw new Error("GEMINI_API_KEY is not set in Supabase secrets.");
    }

    // 🌐 URL endpoint Gemini API
   const API_URL = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${GEMINI_API_KEY}`;

     // BUAT BODY DENGAN SELURUH RIWAYAT
    const requestBody = {
      contents: history // Langsung teruskan seluruh array riwayat
    };

    const geminiResponse = await fetch(API_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(requestBody)
    });

    if (!geminiResponse.ok) {
        const errorBody = await geminiResponse.json();
        throw new Error(`Gemini API Error: ${errorBody.error.message}`);
    }

    const geminiData = await geminiResponse.json();
    const aiResponse = geminiData?.candidates?.[0]?.content?.parts?.[0]?.text;

    if (!aiResponse) {
      throw new Error("AI did not provide a valid text response.");
    }

    return new Response(
      JSON.stringify({ response: aiResponse }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );

  } catch (error) {
    console.error("Error in function:", error);
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    });
  }
})