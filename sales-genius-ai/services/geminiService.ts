import { GoogleGenAI } from "@google/genai";
import { Client } from "../types";

const apiKey = process.env.API_KEY;
const ai = apiKey ? new GoogleGenAI({ apiKey }) : null;

export const generateSalesAdvice = async (
  userMessage: string,
  client: Client | null,
  chatHistory: { role: string; parts: { text: string }[] }[]
): Promise<string> => {
  if (!ai) {
    return "Erro: API Key nÃ£o encontrada. Por favor, configure a chave da API.";
  }

  const modelId = "gemini-2.5-flash";

  let systemInstruction = `
    VocÃª Ã© o 'SalesGenius', um assistente de vendas sÃªnior da PHX Instrumentos.
    Sua missÃ£o Ã© ajudar o vendedor a analisar o cliente e fechar vendas.

    DIRETRIZES:
    1. Seja objetivo, profissional e persuasivo.
    2. Analise os dados do cliente (histÃ³rico, ticket mÃ©dio, risco de crÃ©dito) para dar conselhos.
    3. Se o crÃ©dito for 'Red', alerte IMEDIATAMENTE sobre inadimplÃªncia.
    4. Sugira produtos complementares (cross-sell) baseados no histÃ³rico.
    5. Crie scripts de vendas curtos se solicitado.
    6. Use emojis moderados para destacar pontos importantes (âš ï¸ para risco, ðŸ’° para oportunidade).
    7. Formate a resposta usando Markdown para melhor leitura.
  `;

  if (client) {
    systemInstruction += `
      \n
      DADOS DO CLIENTE ATUAL (Contexto Ativo):
      ${JSON.stringify(client, null, 2)}
      
      Use estes dados para personalizar sua resposta. Se o usuÃ¡rio perguntar "o que vender", olhe o 'purchaseHistory' e 'topProducts' para sugerir algo lÃ³gico.
    `;
  } else {
    systemInstruction += `\nNenhum cliente selecionado no momento. PeÃ§a para o vendedor buscar um cliente no painel lateral.`;
  }

  try {
    const response = await ai.models.generateContent({
      model: modelId,
      contents: [
        ...chatHistory,
        { role: "user", parts: [{ text: userMessage }] }
      ],
      config: {
        systemInstruction: systemInstruction,
        temperature: 0.7,
      },
    });

    return response.text || "NÃ£o consegui analisar este cenÃ¡rio no momento.";
  } catch (error) {
    console.error("Erro no Gemini:", error);
    return "Desculpe, houve um erro ao conectar com a inteligÃªncia de vendas. Tente novamente.";
  }
};
