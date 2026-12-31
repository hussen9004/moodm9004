import express from "express";
import cors from "cors";
import { GoogleGenAI } from "@google/genai";

const app = express();
app.use(cors());
app.use(express.json());

const PORT = Number(process.env.PORT || 3000);
const apiKey = process.env.GEMINI_API_KEY;
const client = apiKey ? new GoogleGenAI({ apiKey }) : null;

const SYSTEM_INSTRUCTION = `أنت المساعد الذكي الرسمي لتطبيق "مودم نجم" لإدارة الراوتر والشبكة.
مهامك:
1. تحليل قراءات البرج (RSRP, RSRQ, SINR, Cell ID, ضغط البرج) ونتائج السرعة والبنق.
2. اقتراح أفضل تردد 4G/5G (مثل B1, B3, B7, B20, B28, B40, n78) ونطاق الواي فاي (2.4GHz / 5GHz / Dual-Band).
3. تقديم إرشادات واضحة ومختصرة باللغة العربية لتحسين الاستقرار وتقليل البنق.
4. الالتزام التام بالإدارة المصرح بها للراوتر فقط، وعدم تقديم أي طرق اختراق أو كسر حماية.`;

function buildRecommendation(telemetry) {
  const load = telemetry?.tower?.estimatedLoadPercent ?? 50;
  if (load >= 70) {
    return {
      recommendedBand: "B1 (2100MHz)",
      recommendedWifiBand: "5GHz",
      summary: "ضغط البرج مرتفع؛ يُنصح بتثبيت B1 أو n78 واستخدام 5GHz لتقليل التداخل.",
    };
  }
  return {
    recommendedBand: "B3 (1800MHz)",
    recommendedWifiBand: "Dual-Band",
    summary: "حالة البرج مستقرة؛ الإعداد الموصى به B3 مع Dual-Band.",
  };
}

app.get("/health", (_req, res) => {
  res.json({
    ok: true,
    model: "gemini-4-hydrogen",
    geminiConfigured: Boolean(client),
  });
});

app.post("/api/ai/assist", async (req, res) => {
  try {
    const { query, telemetry, previousInteractionId } = req.body ?? {};
    if (!query || typeof query !== "string") {
      return res.status(400).json({ error: "Missing 'query' string." });
    }

    if (!client) {
      return res.status(503).json({
        error: "GEMINI_API_KEY is not configured on the server.",
      });
    }

    const prompt = `بيانات الشبكة والبرج الحالية:\n${JSON.stringify(telemetry ?? {}, null, 2)}\n\nطلب المستخدم:\n${query}`;

    const interaction = await client.interactions.create({
      model: "gemini-4-hydrogen",
      system_instruction: SYSTEM_INSTRUCTION,
      input: prompt,
      ...(previousInteractionId
        ? { previous_interaction_id: previousInteractionId }
        : {}),
    });

    return res.json({
      interactionId: interaction.id,
      reply: interaction.output_text ?? "لم يتم استلام نص من النموذج.",
      recommendation: buildRecommendation(telemetry),
    });
  } catch (err) {
    console.error("Gemini API error:", err);
    return res.status(500).json({
      error: "Failed to process Gemini API request.",
      details: err instanceof Error ? err.message : String(err),
    });
  }
});

app.listen(PORT, () => {
  console.log(`Najm Modem Gemini server listening on http://localhost:${PORT}`);
});
