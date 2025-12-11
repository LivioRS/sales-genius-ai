# ==========================================
# SCRIPT DE CRIAÇÃO AUTOMÁTICA DO PROJETO
# SalesGenius AI - PHX
# ==========================================

$projectCheck = Test-Path ".\sales-genius-ai"
if ($projectCheck) {
    Write-Host "A pasta 'sales-genius-ai' já existe. Remova-a ou rode em outro lugar." -ForegroundColor Red
    exit
}

New-Item -ItemType Directory -Force -Path ".\sales-genius-ai" | Out-Null
Set-Location ".\sales-genius-ai"

Write-Host "Criando estrutura de pastas..." -ForegroundColor Green
New-Item -ItemType Directory -Force -Path ".\components" | Out-Null
New-Item -ItemType Directory -Force -Path ".\services" | Out-Null

# 1. package.json
$packageJson = @'
{
  "name": "sales-genius-ai",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@google/genai": "^0.1.0",
    "@supabase/supabase-js": "^2.39.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-markdown": "^9.0.1"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "@vitejs/plugin-react": "^4.2.0",
    "typescript": "^5.2.0",
    "vite": "^5.0.0",
    "autoprefixer": "^10.4.19",
    "postcss": "^8.4.38",
    "tailwindcss": "^3.4.3"
  }
}
'@
Set-Content -Path "package.json" -Value $packageJson -Encoding UTF8

# 2. vite.config.ts
$viteConfig = @'
import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, (process as any).cwd(), '');
  return {
    plugins: [react()],
    define: {
      'process.env.API_KEY': JSON.stringify(env.API_KEY),
      'process.env.SUPABASE_URL': JSON.stringify(env.SUPABASE_URL),
      'process.env.SUPABASE_ANON_KEY': JSON.stringify(env.SUPABASE_ANON_KEY),
    },
  };
});
'@
Set-Content -Path "vite.config.ts" -Value $viteConfig -Encoding UTF8

# 3. tsconfig.json
$tsConfig = @'
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": false,
    "noUnusedParameters": false,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["**/*.ts", "**/*.tsx"],
  "exclude": ["node_modules"]
}
'@
Set-Content -Path "tsconfig.json" -Value $tsConfig -Encoding UTF8

# 4. index.html (Versão Otimizada para Vercel)
$indexHtml = @'
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
    <meta name="theme-color" content="#1e3a8a" />
    <title>SalesGenius AI - PHX</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
      tailwind.config = {
        theme: {
          extend: {
            animation: {
              'fade-in-up': 'fadeInUp 0.5s ease-out',
            },
            keyframes: {
              fadeInUp: {
                '0%': { opacity: '0', transform: 'translateY(10px)' },
                '100%': { opacity: '1', transform: 'translateY(0)' },
              }
            }
          }
        }
      }
    </script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;900&display=swap" rel="stylesheet">
    <style>
      body { font-family: 'Inter', sans-serif; background-color: #f8fafc; }
      .scrollbar-hide::-webkit-scrollbar { display: none; }
      .scrollbar-hide { -ms-overflow-style: none; scrollbar-width: none; }
      .scrollbar-thin::-webkit-scrollbar { width: 6px; }
      .scrollbar-thin::-webkit-scrollbar-track { background: transparent; }
      .scrollbar-thin::-webkit-scrollbar-thumb { background-color: #cbd5e1; border-radius: 20px; }
    </style>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/index.tsx"></script>
  </body>
</html>
'@
Set-Content -Path "index.html" -Value $indexHtml -Encoding UTF8

# 5. index.tsx
$indexTsx = @'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

const rootElement = document.getElementById('root');
if (!rootElement) {
  throw new Error("Could not find root element to mount to");
}

const root = ReactDOM.createRoot(rootElement);
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
'@
Set-Content -Path "index.tsx" -Value $indexTsx -Encoding UTF8

# 6. metadata.json
$metadata = @'
{
  "name": "SalesGenius AI",
  "description": "An intelligent sales assistant for PHX Instruments.",
  "requestFramePermissions": []
}
'@
Set-Content -Path "metadata.json" -Value $metadata -Encoding UTF8

# 7. types.ts
$typesTs = @'
export enum Sender {
  USER = 'user',
  BOT = 'model',
}

export interface Message {
  id: string;
  text: string;
  sender: Sender;
  timestamp: Date;
}

export interface Purchase {
  date: string;
  items: string[];
  totalValue: number;
}

export interface Client {
  id: string;
  mercosId?: string;
  code: string;
  name: string;
  cnpj: string;
  group: string;
  state: string;
  creditStatus: 'Green' | 'Yellow' | 'Red';
  creditLimit: number;
  lastPurchaseDate: string;
  averageTicket: number;
  totalAnnualValue: number;
  topProducts: string[];
  purchaseHistory: Purchase[];
  notes: string;
}
'@
Set-Content -Path "types.ts" -Value $typesTs -Encoding UTF8

# 8. constants.ts
$constantsTs = @'
import { Client } from './types';

export const MOCK_CLIENTS: Client[] = [
  {
    id: '1',
    code: 'P00693',
    name: 'BAR DO ROCK & BLUES',
    cnpj: '12.345.678/0001-99',
    group: 'VAREJO',
    state: 'SP',
    creditStatus: 'Green',
    creditLimit: 50000,
    lastPurchaseDate: '2024-11-05',
    averageTicket: 230,
    totalAnnualValue: 45000,
    topProducts: ['CERVEJEIRA FENDER BK', 'CERVEJEIRA FENDER RED'],
    purchaseHistory: [
      { date: '2024-11-05', items: ['CERVEJEIRA FENDER BK', 'CERVEJEIRA FENDER RED'], totalValue: 230 },
      { date: '2024-09-10', items: ['BANQUETA FENDER', 'COPOS CUSTOM'], totalValue: 1500 }
    ],
    notes: 'Cliente focado em itens de lifestyle e decoração musical.'
  },
  {
    id: '2',
    code: 'P02586',
    name: 'MEGA SOM STORE',
    cnpj: '98.765.432/0001-11',
    group: 'E-COMMERCE',
    state: 'MG',
    creditStatus: 'Red',
    creditLimit: 10000,
    lastPurchaseDate: '2024-04-26',
    averageTicket: 115,
    totalAnnualValue: 16000,
    topProducts: ['CERVEJEIRA FENDER BK', 'GUITARRA STRATO'],
    purchaseHistory: [
      { date: '2024-04-26', items: ['CERVEJEIRA FENDER BK'], totalValue: 115 },
      { date: '2023-12-15', items: ['CABOS', 'PALHETAS'], totalValue: 11000 }
    ],
    notes: 'Atrasou último boleto. Aguardando regularização financeira.'
  },
  {
    id: '3',
    code: 'P04121',
    name: 'MIYATA MUSIC',
    cnpj: '45.123.789/0001-55',
    group: 'VAREJO',
    state: 'SP',
    creditStatus: 'Green',
    creditLimit: 120000,
    lastPurchaseDate: '2024-11-27',
    averageTicket: 3500,
    totalAnnualValue: 85000,
    topProducts: ['CERVEJEIRA FENDER RED', 'GUITARRA TELECASTER'],
    purchaseHistory: [
      { date: '2024-11-27', items: ['CERVEJEIRA FENDER RED'], totalValue: 3500 },
      { date: '2024-08-15', items: ['GUITARRA TELECASTER', 'CUBO 20W'], totalValue: 4200 }
    ],
    notes: 'Cliente tradicional. Compra sazonalmente grandes volumes.'
  },
  {
    id: '4',
    code: 'P00230',
    name: 'CASA DAS TECLAS SUL',
    cnpj: '11.222.333/0001-00',
    group: 'VAREJO',
    state: 'SC',
    creditStatus: 'Green',
    creditLimit: 80000,
    lastPurchaseDate: '2023-11-05',
    averageTicket: 4500,
    totalAnnualValue: 120000,
    topProducts: ['Piano Digital', 'Teclado Arranjador', 'Sintetizador'],
    purchaseHistory: [
      { date: '2023-11-05', items: ['Piano Digital x2'], totalValue: 9000 },
      { date: '2023-10-10', items: ['Teclados Iniciante x10'], totalValue: 15000 }
    ],
    notes: 'Grande parceiro no Sul. Sempre busca novidades em tecnologia.'
  }
];
'@
Set-Content -Path "constants.ts" -Value $constantsTs -Encoding UTF8

# 9. .gitignore
$gitignore = @'
node_modules
.env
dist
.DS_Store
'@
Set-Content -Path ".gitignore" -Value $gitignore -Encoding UTF8

# 10. services/geminiService.ts
$geminiService = @'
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
    return "Erro: API Key não encontrada. Por favor, configure a chave da API.";
  }

  const modelId = "gemini-2.5-flash";

  let systemInstruction = `
    Você é o 'SalesGenius', um assistente de vendas sênior da PHX Instrumentos.
    Sua missão é ajudar o vendedor a analisar o cliente e fechar vendas.

    DIRETRIZES:
    1. Seja objetivo, profissional e persuasivo.
    2. Analise os dados do cliente (histórico, ticket médio, risco de crédito) para dar conselhos.
    3. Se o crédito for 'Red', alerte IMEDIATAMENTE sobre inadimplência.
    4. Sugira produtos complementares (cross-sell) baseados no histórico.
    5. Crie scripts de vendas curtos se solicitado.
    6. Use emojis moderados para destacar pontos importantes (⚠️ para risco, 💰 para oportunidade).
    7. Formate a resposta usando Markdown para melhor leitura.
  `;

  if (client) {
    systemInstruction += `
      \n
      DADOS DO CLIENTE ATUAL (Contexto Ativo):
      ${JSON.stringify(client, null, 2)}
      
      Use estes dados para personalizar sua resposta. Se o usuário perguntar "o que vender", olhe o 'purchaseHistory' e 'topProducts' para sugerir algo lógico.
    `;
  } else {
    systemInstruction += `\nNenhum cliente selecionado no momento. Peça para o vendedor buscar um cliente no painel lateral.`;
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

    return response.text || "Não consegui analisar este cenário no momento.";
  } catch (error) {
    console.error("Erro no Gemini:", error);
    return "Desculpe, houve um erro ao conectar com a inteligência de vendas. Tente novamente.";
  }
};
'@
Set-Content -Path "services/geminiService.ts" -Value $geminiService -Encoding UTF8

# 11. services/supabaseClient.ts
$supabaseClient = @'
import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey = process.env.SUPABASE_ANON_KEY;

export const supabase = (supabaseUrl && supabaseKey) 
  ? createClient(supabaseUrl, supabaseKey) 
  : null;
'@
Set-Content -Path "services/supabaseClient.ts" -Value $supabaseClient -Encoding UTF8

# 12. services/mercosService.ts
$mercosService = @'
const MERCOS_APP_URL = 'https://app.mercos.com';

export const getMercosLoginUrl = (): string => {
  return `${MERCOS_APP_URL}/login/`;
};

export const getMercosClientListUrl = (): string => {
  return `${MERCOS_APP_URL}/clientes/`;
};

export const getMercosClientUrl = (mercosId: string): string => {
  return `${MERCOS_APP_URL}/clientes/${mercosId}/detalhes/`;
};

export const getMercosNewOrderUrl = (mercosId: string): string => {
  return `${MERCOS_APP_URL}/pedidos/novo/?cliente_id=${mercosId}`;
};
'@
Set-Content -Path "services/mercosService.ts" -Value $mercosService -Encoding UTF8

# 13. services/clientService.ts
$clientService = @'
import { supabase } from './supabaseClient';
import { MOCK_CLIENTS } from '../constants';
import { Client, Purchase } from '../types';

const enrichClientWithSales = (clientRow: any, salesRows: any[]): Client => {
  const salesByDate: Record<string, { total: number; items: string[] }> = {};
  const productCount: Record<string, number> = {};
  let totalValue = 0;

  salesRows.forEach(sale => {
    const date = sale['Data Faturamento'];
    const price = Number(sale['Preco Med Unit'] || 0);
    const item = sale['Descrição do item'] || 'Item sem descrição';

    totalValue += price;

    if (!salesByDate[date]) {
      salesByDate[date] = { total: 0, items: [] };
    }
    salesByDate[date].total += price;
    salesByDate[date].items.push(item);

    productCount[item] = (productCount[item] || 0) + 1;
  });

  const purchaseHistory: Purchase[] = Object.keys(salesByDate).map(date => ({
    date,
    totalValue: salesByDate[date].total,
    items: salesByDate[date].items.length > 5 
      ? [...salesByDate[date].items.slice(0, 5), `+${salesByDate[date].items.length - 5} outros`] 
      : salesByDate[date].items
  })).sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime());

  const topProducts = Object.entries(productCount)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 5)
    .map(entry => entry[0]);

  const lastPurchaseDate = purchaseHistory.length > 0 ? purchaseHistory[0].date : (clientRow['Ultima Compra'] || new Date().toISOString());
  const averageTicket = purchaseHistory.length > 0 ? totalValue / purchaseHistory.length : 0;
  
  const id = clientRow.id?.toString();

  return {
    id: id,
    mercosId: clientRow['mercos_id'], 
    code: clientRow['Codigo'] || clientRow['Codigo Cliente'] || clientRow['codigo'] || 'N/A',
    name: clientRow['Nome Cliente'] || clientRow['Razão Social'] || clientRow['nome'] || 'Desconhecido',
    cnpj: clientRow['CNPJ'] || clientRow['cnpj'] || '',
    group: clientRow['Grupo Cliente'] || clientRow['grupo'] || 'Geral',
    state: clientRow['Estado'] || clientRow['estado'] || 'BR',
    creditStatus: (clientRow['Status Credito'] === 'Bloqueado' || clientRow['status_credito'] === 'Bloqueado') ? 'Red' 
                : (clientRow['Status Credito'] === 'Alerta' || clientRow['status_credito'] === 'Alerta') ? 'Yellow' 
                : 'Green',
    creditLimit: Number(clientRow['Limite Credito'] || clientRow['limite'] || 0),
    lastPurchaseDate,
    averageTicket,
    totalAnnualValue: totalValue,
    topProducts,
    purchaseHistory,
    notes: clientRow['Observacoes'] || clientRow['obs'] || ''
  };
};

export const searchClients = async (term: string): Promise<Client[]> => {
  if (!term || term.length < 2) return [];

  const cleanTerm = term.replace(/[^\d]/g, '');

  if (supabase) {
    try {
      let searchFilter = `"Nome Cliente".ilike.%${term}%,"Razão Social".ilike.%${term}%,"Codigo".ilike.%${term}%,"Codigo Cliente".ilike.%${term}%,"CNPJ".ilike.%${term}%`;
      
      if (cleanTerm.length > 2 && cleanTerm !== term) {
        searchFilter += `,"CNPJ".ilike.%${cleanTerm}%`;
      }

      if (cleanTerm.length === 14) {
         const formattedCNPJ = cleanTerm.replace(/^(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})$/, "$1.$2.$3/$4-$5");
         if (formattedCNPJ !== term) {
             searchFilter += `,"CNPJ".ilike.%${formattedCNPJ}%`;
         }
      }

      const { data: clients, error: clientError } = await supabase
        .from('clientes')
        .select('*')
        .or(searchFilter)
        .limit(5);

      if (clientError) throw clientError;
      if (!clients || clients.length === 0) return [];

      const clientCodes = clients.map(c => c['Codigo'] || c['Codigo Cliente'] || c['codigo']).filter(Boolean);
      
      let salesData: any[] = [];
      if (clientCodes.length > 0) {
        const { data: sales, error: salesError } = await supabase
          .from('vendas')
          .select('*')
          .in('Codigo Cliente', clientCodes)
          .order('Data Faturamento', { ascending: false });
          
        if (!salesError && sales) {
          salesData = sales;
        }
      }

      return clients.map(client => {
        const code = client['Codigo'] || client['Codigo Cliente'] || client['codigo'];
        const clientSales = salesData.filter(s => s['Codigo Cliente'] === code);
        return enrichClientWithSales(client, clientSales);
      });

    } catch (err) {
      console.error('❌ Falha na conexão ou query:', err);
      return []; 
    }
  }

  return MOCK_CLIENTS.filter(c => {
    const matchesText = c.name.toLowerCase().includes(term.toLowerCase()) || 
                        c.code.toLowerCase().includes(term.toLowerCase());
    const dbCnpjClean = c.cnpj.replace(/[^\d]/g, '');
    const matchesCnpj = cleanTerm.length > 2 && dbCnpjClean.includes(cleanTerm);
    return matchesText || matchesCnpj;
  });
};

export const isOnlineMode = (): boolean => !!supabase;
'@
Set-Content -Path "services/clientService.ts" -Value $clientService -Encoding UTF8

# 14. components/ClientCard.tsx
$clientCard = @'
import React, { useState } from 'react';
import { Client } from '../types';
import { getMercosClientUrl, getMercosClientListUrl } from '../services/mercosService';

interface ClientCardProps {
  client: Client;
}

const ClientCard: React.FC<ClientCardProps> = ({ client }) => {
  const [copied, setCopied] = useState(false);

  const statusConfig = {
    Green: { color: 'emerald', bg: 'bg-emerald-50', text: 'text-emerald-700', border: 'border-emerald-200', label: 'Crédito Aprovado' },
    Yellow: { color: 'amber', bg: 'bg-amber-50', text: 'text-amber-700', border: 'border-amber-200', label: 'Alerta de Crédito' },
    Red: { color: 'rose', bg: 'bg-rose-50', text: 'text-rose-700', border: 'border-rose-200', label: 'Crédito Bloqueado' },
  };

  const status = statusConfig[client.creditStatus] || statusConfig.Green;

  const handleMercosClick = (e: React.MouseEvent<HTMLAnchorElement>) => {
    if (!client.mercosId) {
      const textToCopy = client.cnpj || client.name;
      navigator.clipboard.writeText(textToCopy).then(() => {
        setCopied(true);
        setTimeout(() => setCopied(false), 3000);
      });
    }
  };

  return (
    <div className="bg-white rounded-2xl shadow-lg shadow-slate-200/50 border border-slate-100 overflow-hidden relative group transition-all hover:shadow-xl">
      <div className={`absolute top-0 left-0 w-full h-1.5 bg-${status.color}-500`}></div>
      <div className="p-6 space-y-5">
        <div className="flex justify-between items-start">
          <div>
            <h2 className="text-xl font-bold text-slate-800 leading-tight">{client.name}</h2>
            <div className="flex items-center gap-2 mt-1">
                <span className="font-mono text-xs text-slate-400 bg-slate-50 px-1.5 py-0.5 rounded border border-slate-100">{client.code}</span>
                <span className="text-xs text-slate-400">•</span>
                <span className="text-xs text-slate-500 font-medium">{client.cnpj}</span>
            </div>
          </div>
          <div className={`px-2.5 py-1 rounded-lg text-[10px] font-bold uppercase tracking-wide border flex items-center gap-1.5 ${status.bg} ${status.text} ${status.border}`}>
            <span className={`w-1.5 h-1.5 rounded-full bg-${status.color}-500`}></span>
            {status.label}
          </div>
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div className="bg-slate-50 p-3.5 rounded-xl border border-slate-100 group-hover:border-indigo-100 transition-colors">
            <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-1">Ticket Médio</p>
            <p className="text-lg font-bold text-slate-700">R$ {client.averageTicket.toLocaleString('pt-BR')}</p>
          </div>
          <div className="bg-slate-50 p-3.5 rounded-xl border border-slate-100 group-hover:border-indigo-100 transition-colors">
            <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-1">Total Anual</p>
            <p className="text-lg font-bold text-slate-700">R$ {client.totalAnnualValue.toLocaleString('pt-BR')}</p>
          </div>
        </div>

        <div>
          <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-2.5">Preferências de Compra</p>
          <div className="flex flex-wrap gap-2">
            {client.topProducts.map((prod, idx) => (
              <span key={idx} className="bg-white text-slate-600 text-xs font-medium px-2.5 py-1 rounded-lg border border-slate-200 shadow-sm hover:border-indigo-200 hover:text-indigo-600 transition-colors">
                {prod}
              </span>
            ))}
          </div>
        </div>

        {client.purchaseHistory && client.purchaseHistory.length > 0 && (
          <div className="pt-2">
            <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-2.5">Histórico de Pedidos</p>
            <div className="space-y-3 max-h-48 overflow-y-auto pr-2 scrollbar-thin scrollbar-thumb-slate-200 scrollbar-track-transparent">
              {client.purchaseHistory.map((purchase, idx) => (
                <div key={idx} className="flex justify-between items-start border-l-2 border-slate-100 pl-3 py-0.5 hover:border-indigo-300 transition-colors group/item">
                  <div className="flex-1 pr-2">
                    <p className="text-[10px] text-slate-400 font-medium mb-0.5 flex items-center gap-1">
                      {new Date(purchase.date).toLocaleDateString('pt-BR')}
                    </p>
                    <p className="text-xs text-slate-700 font-medium leading-snug line-clamp-2" title={purchase.items.join(', ')}>
                      {purchase.items.join(', ')}
                    </p>
                  </div>
                  <div className="text-right">
                    <span className="text-xs font-bold text-slate-700 block bg-slate-50 px-1.5 py-0.5 rounded border border-slate-100 group-hover/item:bg-indigo-50 group-hover/item:text-indigo-700 group-hover/item:border-indigo-100 transition-colors">
                      R$ {purchase.totalValue.toLocaleString('pt-BR')}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        <div className="flex flex-col gap-4 pt-4 border-t border-slate-50">
           
           <div className="flex items-center justify-between">
              <div className="flex flex-col">
                <span className="text-[10px] text-slate-400 uppercase font-bold">Última Compra</span>
                <span className="text-xs font-semibold text-slate-700">{new Date(client.lastPurchaseDate).toLocaleDateString('pt-BR')}</span>
              </div>
              <div className="text-right">
                 <span className="text-[10px] text-slate-400 block mb-0.5">Recência</span>
                 <span className="text-xs bg-slate-100 text-slate-500 px-2 py-0.5 rounded-full font-medium">
                   {Math.floor((new Date().getTime() - new Date(client.lastPurchaseDate).getTime()) / (1000 * 3600 * 24))} dias
                 </span>
              </div>
           </div>

           <a 
             href={client.mercosId ? getMercosClientUrl(client.mercosId) : getMercosClientListUrl()}
             target="_blank"
             rel="noopener noreferrer"
             onClick={handleMercosClick}
             className="flex items-center justify-center gap-2 w-full py-2.5 rounded-xl bg-[#00A7CF] hover:bg-[#0090b3] text-white text-xs font-bold transition-all shadow-md shadow-cyan-100 hover:shadow-cyan-200 relative overflow-hidden"
           >
              {copied ? (
                 <span className="animate-fade-in-up flex items-center gap-2">
                   <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" className="w-4 h-4">
                     <path fillRule="evenodd" d="M16.704 4.153a.75.75 0 0 1 .143 1.052l-8 10.5a.75.75 0 0 1-1.127.075l-4.5-4.5a.75.75 0 0 1 1.06-1.06l3.894 3.893 7.48-9.817a.75.75 0 0 1 1.05-.143Z" clipRule="evenodd" />
                   </svg>
                   CNPJ Copiado!
                 </span>
              ) : (
                <>
                  <svg viewBox="0 0 24 24" fill="currentColor" className="w-4 h-4">
                    <path d="M12 2C6.48 2 2 6.48 2 12C2 17.52 6.48 22 12 22C17.52 22 22 17.52 22 12C22 6.48 17.52 2 12 2ZM10 17L5 12L6.41 10.59L10 14.17L17.59 6.58L19 8L10 17Z" />
                  </svg>
                  {client.mercosId ? 'Acessar no Mercos' : 'Localizar no Mercos'}
                </>
              )}
           </a>
           {!client.mercosId && !copied && (
              <p className="text-[9px] text-slate-400 text-center -mt-2">
                 *Copia CNPJ e abre lista de clientes
              </p>
           )}
        </div>
        
        {client.notes && (
            <div className="bg-amber-50/50 border border-amber-100 p-3 rounded-lg flex gap-2 items-start mt-2">
                <span className="text-amber-400 mt-0.5 text-xs">⚠️</span>
                <div>
                    <p className="text-[10px] text-amber-800 font-bold uppercase">Observação Interna</p>
                    <p className="text-xs text-amber-700/80 leading-relaxed mt-0.5">{client.notes}</p>
                </div>
            </div>
        )}
      </div>
    </div>
  );
};

export default ClientCard;
'@
Set-Content -Path "components/ClientCard.tsx" -Value $clientCard -Encoding UTF8

# 15. components/LoginScreen.tsx
$loginScreen = @'
import React from 'react';

const LoginScreen: React.FC = () => {
  return null;
};

export default LoginScreen;
'@
Set-Content -Path "components/LoginScreen.tsx" -Value $loginScreen -Encoding UTF8

# 16. App.tsx
$appTsx = @'
import React, { useState, useRef, useEffect } from 'react';
import { Client, Message, Sender } from './types';
import ClientCard from './components/ClientCard';
import { generateSalesAdvice } from './services/geminiService';
import { searchClients, isOnlineMode } from './services/clientService';
import { getMercosLoginUrl } from './services/mercosService';
import Markdown from 'react-markdown';

const App: React.FC = () => {
  const [searchTerm, setSearchTerm] = useState('');
  const [filteredClients, setFilteredClients] = useState<Client[]>([]);
  const [selectedClient, setSelectedClient] = useState<Client | null>(null);
  const [isOnline, setIsOnline] = useState(false);
  const [showBanner, setShowBanner] = useState(true);
  
  const [messages, setMessages] = useState<Message[]>([
    {
      id: 'welcome',
      text: 'Olá! Sou seu assistente de vendas PHX. Selecione um cliente no menu lateral para analisarmos o perfil e sugerirmos produtos.',
      sender: Sender.BOT,
      timestamp: new Date()
    }
  ]);
  const [input, setInput] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [isSearching, setIsSearching] = useState(false);
  const messagesEndRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    setIsOnline(isOnlineMode());
  }, []);

  useEffect(() => {
    if (selectedClient) {
      document.title = `SalesGenius | ${selectedClient.name}`;
    } else {
      document.title = 'SalesGenius AI - PHX Instrumentos';
    }
  }, [selectedClient]);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, isLoading]);

  useEffect(() => {
    const delayDebounceFn = setTimeout(async () => {
      if (searchTerm.length > 0) {
        setIsSearching(true);
        try {
          const results = await searchClients(searchTerm);
          setFilteredClients(results);
        } catch (e) {
          console.error(e);
          setFilteredClients([]);
        } finally {
          setIsSearching(false);
        }
      } else {
        setFilteredClients([]);
      }
    }, 300);

    return () => clearTimeout(delayDebounceFn);
  }, [searchTerm]);

  const handleSelectClient = (client: Client) => {
    setSelectedClient(client);
    setSearchTerm('');
    setFilteredClients([]);
    setMessages(prev => [
      ...prev,
      {
        id: Date.now().toString(),
        text: `Dados de **${client.name}** carregados. \n\nAnalisei o histórico e o perfil de crédito. Como posso ajudar a fechar uma venda hoje?`,
        sender: Sender.BOT,
        timestamp: new Date()
      }
    ]);
  };

  const handleSendMessage = async () => {
    if (!input.trim() || isLoading) return;

    const userMsg: Message = {
      id: Date.now().toString(),
      text: input,
      sender: Sender.USER,
      timestamp: new Date()
    };

    setMessages(prev => [...prev, userMsg]);
    setInput('');
    setIsLoading(true);

    try {
      const historyForApi = messages.map(m => ({
        role: m.sender === Sender.USER ? 'user' : 'model',
        parts: [{ text: m.text }]
      }));

      const responseText = await generateSalesAdvice(
        userMsg.text, 
        selectedClient, 
        historyForApi
      );

      const botMsg: Message = {
        id: (Date.now() + 1).toString(),
        text: responseText,
        sender: Sender.BOT,
        timestamp: new Date()
      };

      setMessages(prev => [...prev, botMsg]);
    } catch (error) {
      console.error(error);
    } finally {
      setIsLoading(false);
    }
  };

  const handleKeyPress = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      handleSendMessage();
    }
  };

  return (
    <div className="flex h-[100dvh] w-full bg-slate-50 overflow-hidden font-sans text-slate-800">
      <div className="w-96 bg-white border-r border-slate-200 flex flex-col hidden md:flex shadow-[4px_0_24px_-12px_rgba(0,0,0,0.1)] z-20">
        <div className="p-6 border-b border-slate-100 bg-white">
          <div className="flex justify-between items-center mb-4">
             <img 
                src="https://phxinstrumentos.com.br/wp-content/uploads/2022/08/Logo-PHX-Azul.png" 
                alt="PHX Instrumentos" 
                className="h-8 w-auto object-contain"
             />
            <div className={`px-2 py-1 rounded-md text-[10px] font-bold uppercase tracking-wider flex items-center gap-1.5 border ${isOnline ? 'bg-emerald-50 text-emerald-700 border-emerald-200' : 'bg-amber-50 text-amber-700 border-amber-200'}`}>
                <span className={`w-2 h-2 rounded-full ${isOnline ? 'bg-emerald-500' : 'bg-amber-500'} animate-pulse`}></span>
                {isOnline ? 'Online' : 'Demo'}
            </div>
          </div>
          <div className="flex items-center justify-between">
            <p className="text-xs text-slate-400 font-medium pl-1">Assistente de Vendas</p>
          </div>
          <a 
              href={getMercosLoginUrl()}
              target="_blank"
              rel="noopener noreferrer" 
              className="mt-3 flex items-center justify-center gap-2 w-full py-2.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-white text-xs font-bold transition-all shadow-md group"
            >
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" className="w-4 h-4 text-slate-400 group-hover:text-white transition-colors">
                <path fillRule="evenodd" d="M3 4.25A2.25 2.25 0 0 1 5.25 2h5.5A2.25 2.25 0 0 1 13 4.25v2a.75.75 0 0 1-1.5 0v-2a.75.75 0 0 0-.75-.75h-5.5a.75.75 0 0 0-.75.75v11.5c0 .414.336.75.75.75h5.5a.75.75 0 0 0 .75-.75v-2a.75.75 0 0 1 1.5 0v2A2.25 2.25 0 0 1 10.75 18h-5.5A2.25 2.25 0 0 1 3 15.75v-11.5Z" clipRule="evenodd" />
                <path fillRule="evenodd" d="M19 10a.75.75 0 0 0-.75-.75H8.704l1.048-.943a.75.75 0 1 0-1.004-1.114l-2.5 2.25a.75.75 0 0 0 0 1.114l2.5 2.25a.75.75 0 1 0 1.004-1.114l-1.048-.943h9.546A.75.75 0 0 0 19 10Z" clipRule="evenodd" />
              </svg>
              Acessar Painel Mercos
          </a>
        </div>
        <div className="p-5 flex-1 overflow-y-auto scrollbar-hide">
          {showBanner && !selectedClient && (
            <div className="mb-6 relative overflow-hidden rounded-2xl bg-[#FFD700] p-5 shadow-xl shadow-yellow-200/50 group cursor-pointer transition-all hover:scale-[1.02] hover:shadow-yellow-300/50">
              <div className="absolute right-[-20px] bottom-[-20px] w-32 h-32 opacity-20 rotate-12">
                   <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" className="w-full h-full text-blue-900">
                     <path d="M19.9 2.1a1 1 0 00-1.2.2L15 6H9l-4.7 4.7A3 3 0 003.8 15l-1.4 1.4a1 1 0 101.4 1.4l1.4-1.4a3 3 0 004.3-.5L14.2 11h2.6l3.2 3.2a1 1 0 001.6-1.2l-.7-.7 1.8-1.8a1 1 0 00-1.4-1.4L19.5 11l-3.2-3.2 3.2-4a1 1 0 00.4-1.7z" />
                   </svg>
              </div>
              <div className="relative z-10 flex flex-col gap-1.5">
                <div className="flex justify-between items-start">
                   <span className="inline-flex items-center gap-1.5 rounded-full bg-blue-900/10 px-2.5 py-1 text-[10px] font-extrabold text-blue-900 border border-blue-900/10">
                      <span className="text-blue-900">★</span> LANÇAMENTO
                   </span>
                   <button onClick={(e) => { e.stopPropagation(); setShowBanner(false); }} className="text-blue-900/40 hover:text-blue-900 transition-colors">
                      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" className="size-4">
                        <path d="M6.28 5.22a.75.75 0 0 0-1.06 1.06L8.94 10l-3.72 3.72a.75.75 0 1 0 1.06 1.06L10 11.06l3.72 3.72a.75.75 0 1 0 1.06-1.06L11.06 10l3.72-3.72a.75.75 0 0 0-1.06-1.06L10 8.94 6.28 5.22Z" />
                      </svg>
                   </button>
                </div>
                <h3 className="text-xl font-black text-blue-900 leading-none mt-2 tracking-tight">LINHA BEATLES</h3>
                <p className="text-xs text-blue-800 font-semibold leading-relaxed max-w-[80%]">Yellow Submarine & Sgt. Pepper's disponíveis!</p>
                <div className="mt-4 flex items-center gap-3">
                   <div className="w-16 h-16 bg-white/50 rounded-lg flex items-center justify-center overflow-hidden shadow-sm border border-white/60">
                      <img 
                        src="https://phxinstrumentos.com.br/wp-content/uploads/2023/07/Bateria-Infantil-Beatles-Yellow-Submarine-3-pecas-PHX-Instrumentos-300x300.png" 
                        alt="Bateria Beatles"
                        className="w-full h-full object-contain"
                        onError={(e) => { (e.target as HTMLImageElement).src = "https://via.placeholder.com/150?text=Bateria"; }}
                      />
                   </div>
                   <a 
                     href="https://phx.mercos.com/" 
                     target="_blank" 
                     rel="noopener noreferrer"
                     className="bg-blue-900 text-white text-[10px] font-bold py-2 px-3 rounded-lg shadow-md hover:bg-blue-800 transition-colors text-center inline-flex items-center"
                     onClick={(e) => e.stopPropagation()}
                   >
                      Ver Catálogo
                   </a>
                </div>
              </div>
            </div>
          )}
          <div className="relative mb-8 group">
            <label className="text-[10px] font-bold text-slate-400 uppercase tracking-widest mb-2 block ml-1">Buscar Cliente</label>
            <div className="relative transform transition-all duration-200 focus-within:scale-[1.02]">
                <input
                    type="text"
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    placeholder="Nome, CNPJ ou Código..."
                    className="w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 text-slate-700 rounded-xl focus:ring-2 focus:ring-blue-900/20 focus:border-blue-900 outline-none transition-all placeholder:text-slate-400 text-sm font-medium shadow-sm"
                />
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={2} stroke="currentColor" className="size-5 absolute left-3.5 top-3 text-slate-400 group-focus-within:text-blue-900 transition-colors">
                    <path strokeLinecap="round" strokeLinejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
                </svg>
                {isSearching && (
                    <div className="absolute right-3.5 top-3.5">
                        <div className="w-4 h-4 border-2 border-blue-900 border-t-transparent rounded-full animate-spin"></div>
                    </div>
                )}
            </div>
            {(filteredClients.length > 0 || (searchTerm.length > 0 && !isSearching)) && (
              <div className="absolute z-30 w-full mt-2 bg-white border border-slate-100 rounded-xl shadow-2xl max-h-64 overflow-y-auto overflow-x-hidden animate-fade-in-up">
                {filteredClients.length > 0 ? (
                  filteredClients.map(client => (
                    <button
                      key={client.id}
                      onClick={() => handleSelectClient(client)}
                      className="w-full text-left px-4 py-3.5 hover:bg-slate-50 transition-colors border-b border-slate-50 last:border-0 group"
                    >
                      <p className="font-bold text-slate-700 group-hover:text-blue-900 transition-colors text-sm">{client.name}</p>
                      <div className="flex items-center gap-2 mt-1">
                          <span className="text-[10px] bg-slate-100 text-slate-500 px-1.5 py-0.5 rounded font-mono">{client.code}</span>
                          <span className="text-[10px] text-slate-400 uppercase tracking-wide">{client.group}</span>
                      </div>
                    </button>
                  ))
                ) : (
                  <div className="px-4 py-6 text-center">
                    <p className="text-sm text-slate-500 mb-1">Nada encontrado para <span className="font-semibold text-slate-800">"{searchTerm}"</span></p>
                    {isOnline && <p className="text-[10px] text-rose-400">Verifique se o cliente existe no banco.</p>}
                  </div>
                )}
              </div>
            )}
          </div>
          {selectedClient ? (
            <div className="animate-fade-in-up">
              <ClientCard client={selectedClient} />
              <div className="mt-8">
                 <h3 className="text-xs font-bold text-slate-400 uppercase tracking-widest mb-3 ml-1">Sugestões de Ação</h3>
                 <div className="space-y-2.5">
                    {[
                        { icon: "✨", text: "Sugerir Oportunidade", prompt: "Analise o histórico de compras e me dê uma sugestão de venda para hoje." },
                        { icon: "📦", text: "Ofertar Produtos", prompt: "Baseado no histórico de compras e top produtos, sugira 3 itens específicos para eu ofertar agora." },
                        { icon: "📱", text: "Script WhatsApp", prompt: "Escreva um script curto de WhatsApp oferecendo os produtos que ele mais compra." }
                    ].map((action, idx) => (
                        <button 
                            key={idx}
                            onClick={() => { setInput(action.prompt); handleSendMessage(); }}
                            className="w-full text-left flex items-center gap-3 p-3 bg-white border border-slate-200 hover:border-blue-300 hover:shadow-md hover:-translate-y-0.5 rounded-xl transition-all duration-200 group"
                        >
                            <span className="text-lg group-hover:scale-110 transition-transform">{action.icon}</span>
                            <span className="text-sm font-medium text-slate-600 group-hover:text-blue-900">{action.text}</span>
                        </button>
                    ))}
                 </div>
              </div>
            </div>
          ) : (
            <div className="h-40 flex flex-col items-center justify-center text-center opacity-40">
                <div className="bg-slate-100 p-4 rounded-full mb-4">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="size-8 text-slate-400">
                        <path strokeLinecap="round" strokeLinejoin="round" d="M15.75 6a3.75 3.75 0 1 1-7.5 0 3.75 3.75 0 0 1 7.5 0ZM4.501 20.118a7.5 7.5 0 0 1 14.998 0A17.933 17.933 0 0 1 12 21.75c-2.676 0-5.216-.584-7.499-1.632Z" />
                    </svg>
                </div>
                <p className="text-sm font-medium text-slate-500">Selecione um cliente para ver detalhes</p>
                {!isOnline && <p className="text-[10px] text-amber-600 mt-2 font-medium bg-amber-50 px-2 py-1 rounded">Modo Demonstração (Offline)</p>}
            </div>
          )}
        </div>
        <div className="p-4 border-t border-slate-100 flex flex-col gap-2 text-center">
            <p className="text-[10px] text-slate-300">© 2024 PHX Instrumentos</p>
        </div>
      </div>
      <div className="flex-1 flex flex-col bg-slate-50 h-full relative z-0">
        <div className="md:hidden bg-white/90 backdrop-blur-md p-4 border-b border-slate-200 flex justify-between items-center shadow-sm sticky top-0 z-10">
             <img 
                src="https://phxinstrumentos.com.br/wp-content/uploads/2022/08/Logo-PHX-Azul.png" 
                alt="PHX Instrumentos" 
                className="h-6 w-auto object-contain"
             />
            <div className="flex items-center gap-2">
                <a href={getMercosLoginUrl()} target="_blank" rel="noreferrer" className="text-[10px] font-bold text-blue-600 bg-blue-50 px-2 py-1 rounded">Login Mercos</a>
                <button 
                    onClick={() => {
                    const term = prompt("Buscar Cliente (Digite o nome):");
                    if(term) setSearchTerm(term);
                    }} 
                    className="text-slate-600 bg-slate-100 p-2.5 rounded-full hover:bg-slate-200 transition-colors"
                >
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="size-5">
                        <path strokeLinecap="round" strokeLinejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
                    </svg>
                </button>
            </div>
        </div>
        <div className="flex-1 overflow-y-auto p-4 md:p-8 space-y-8 scroll-smooth">
          {messages.map((msg, idx) => (
            <div
              key={msg.id}
              className={`flex items-end gap-3 ${msg.sender === Sender.USER ? 'justify-end' : 'justify-start'} animate-fade-in-up`}
              style={{ animationDelay: `${idx * 0.05}s` }}
            >
              {msg.sender === Sender.BOT && (
                  <div className="w-8 h-8 rounded-full bg-blue-900 flex items-center justify-center text-white shadow-lg shadow-blue-200 flex-shrink-0">
                     <span className="text-[10px] font-bold">PHX</span>
                  </div>
              )}
              <div
                className={`max-w-[85%] md:max-w-[75%] px-6 py-4 shadow-sm relative ${
                  msg.sender === Sender.USER
                    ? 'bg-blue-600 text-white rounded-2xl rounded-tr-none shadow-blue-200'
                    : 'bg-white text-slate-700 border border-slate-100 rounded-2xl rounded-tl-none'
                }`}
              >
                {msg.sender === Sender.BOT ? (
                    <div className="prose prose-sm max-w-none prose-slate prose-p:leading-relaxed prose-a:text-blue-600 prose-strong:text-blue-900 prose-headings:text-slate-800">
                        <Markdown>{msg.text}</Markdown>
                    </div>
                ) : (
                    <p className="whitespace-pre-wrap leading-relaxed">{msg.text}</p>
                )}
                <span className={`text-[10px] mt-2 block opacity-70 ${msg.sender === Sender.USER ? 'text-blue-100 text-right' : 'text-slate-400'}`}>
                  {msg.timestamp.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'})}
                </span>
              </div>
            </div>
          ))}
          {isLoading && (
            <div className="flex justify-start items-center gap-3">
              <div className="w-8 h-8 rounded-full bg-blue-900 flex items-center justify-center text-white shadow-lg shadow-blue-200 opacity-50">
                   <span className="text-[10px] font-bold">PHX</span>
              </div>
              <div className="bg-white px-4 py-3 rounded-2xl rounded-tl-none border border-slate-100 shadow-sm flex items-center gap-2">
                <div className="w-1.5 h-1.5 bg-blue-400 rounded-full animate-bounce"></div>
                <div className="w-1.5 h-1.5 bg-blue-400 rounded-full animate-bounce delay-100"></div>
                <div className="w-1.5 h-1.5 bg-blue-400 rounded-full animate-bounce delay-200"></div>
              </div>
            </div>
          )}
          <div ref={messagesEndRef} className="h-4" />
        </div>
        <div className="p-4 md:p-6 bg-white/80 backdrop-blur-md border-t border-slate-200/50 absolute bottom-0 w-full z-20">
          <div className="max-w-4xl mx-auto relative flex items-end gap-3">
             <div className="relative flex-1 group">
                <textarea
                    value={input}
                    onChange={(e) => setInput(e.target.value)}
                    onKeyDown={handleKeyPress}
                    disabled={isLoading}
                    placeholder={selectedClient ? `Pergunte sobre ${selectedClient.name} ou digite uma dúvida...` : "Selecione um cliente para começar..."}
                    className="w-full bg-slate-100 border-2 border-transparent focus:border-blue-900/20 focus:bg-white rounded-2xl pl-5 pr-12 py-3.5 focus:ring-0 transition-all resize-none max-h-32 min-h-[56px] shadow-inner text-slate-700 placeholder:text-slate-400 disabled:opacity-50 disabled:cursor-not-allowed"
                    rows={1}
                />
             </div>
            <button
              onClick={handleSendMessage}
              disabled={isLoading || !input.trim()}
              className="bg-blue-900 hover:bg-blue-800 disabled:bg-slate-300 disabled:cursor-not-allowed text-white rounded-2xl p-3.5 transition-all shadow-lg shadow-blue-200 hover:shadow-blue-300 active:scale-95 flex-shrink-0"
            >
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" className="size-6">
                <path d="M3.478 2.404a.75.75 0 0 0-.926.941l2.432 7.905H13.5a.75.75 0 0 1 0 1.5H4.984l-2.432 7.905a.75.75 0 0 0 .926.94 60.519 60.519 0 0 0 18.445-8.986.75.75 0 0 0 0-1.218A60.517 60.517 0 0 0 3.478 2.404Z" />
              </svg>
            </button>
          </div>
          <p className="text-center text-[10px] text-slate-400 mt-2 font-medium tracking-wide">
            Powered by Gemini 2.5 Flash • Dados protegidos e criptografados
          </p>
        </div>
      </div>
    </div>
  );
};

export default App;
'@
Set-Content -Path "App.tsx" -Value $appTsx -Encoding UTF8

Write-Host "✅ Projeto criado com sucesso na pasta 'sales-genius-ai'!" -ForegroundColor Green
Write-Host "Agora rode:"
Write-Host "cd sales-genius-ai"
Write-Host "git init"
Write-Host "git add ."
Write-Host "git commit -m 'deploy'"
Write-Host "... e envie para o GitHub!"