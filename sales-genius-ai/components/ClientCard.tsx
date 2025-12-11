import React, { useState } from 'react';
import { Client } from '../types';
import { getMercosClientUrl, getMercosClientListUrl } from '../services/mercosService';

interface ClientCardProps {
  client: Client;
}

const ClientCard: React.FC<ClientCardProps> = ({ client }) => {
  const [copied, setCopied] = useState(false);

  const statusConfig = {
    Green: { color: 'emerald', bg: 'bg-emerald-50', text: 'text-emerald-700', border: 'border-emerald-200', label: 'CrÃ©dito Aprovado' },
    Yellow: { color: 'amber', bg: 'bg-amber-50', text: 'text-amber-700', border: 'border-amber-200', label: 'Alerta de CrÃ©dito' },
    Red: { color: 'rose', bg: 'bg-rose-50', text: 'text-rose-700', border: 'border-rose-200', label: 'CrÃ©dito Bloqueado' },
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
                <span className="text-xs text-slate-400">â€¢</span>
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
            <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-1">Ticket MÃ©dio</p>
            <p className="text-lg font-bold text-slate-700">R$ {client.averageTicket.toLocaleString('pt-BR')}</p>
          </div>
          <div className="bg-slate-50 p-3.5 rounded-xl border border-slate-100 group-hover:border-indigo-100 transition-colors">
            <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-1">Total Anual</p>
            <p className="text-lg font-bold text-slate-700">R$ {client.totalAnnualValue.toLocaleString('pt-BR')}</p>
          </div>
        </div>

        <div>
          <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-2.5">PreferÃªncias de Compra</p>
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
            <p className="text-[10px] text-slate-400 font-bold uppercase tracking-wider mb-2.5">HistÃ³rico de Pedidos</p>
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
                <span className="text-[10px] text-slate-400 uppercase font-bold">Ãšltima Compra</span>
                <span className="text-xs font-semibold text-slate-700">{new Date(client.lastPurchaseDate).toLocaleDateString('pt-BR')}</span>
              </div>
              <div className="text-right">
                 <span className="text-[10px] text-slate-400 block mb-0.5">RecÃªncia</span>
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
                <span className="text-amber-400 mt-0.5 text-xs">âš ï¸</span>
                <div>
                    <p className="text-[10px] text-amber-800 font-bold uppercase">ObservaÃ§Ã£o Interna</p>
                    <p className="text-xs text-amber-700/80 leading-relaxed mt-0.5">{client.notes}</p>
                </div>
            </div>
        )}
      </div>
    </div>
  );
};

export default ClientCard;
