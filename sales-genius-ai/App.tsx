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
      text: 'OlÃ¡! Sou seu assistente de vendas PHX. Selecione um cliente no menu lateral para analisarmos o perfil e sugerirmos produtos.',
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
        text: `Dados de **${client.name}** carregados. \n\nAnalisei o histÃ³rico e o perfil de crÃ©dito. Como posso ajudar a fechar uma venda hoje?`,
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
                      <span className="text-blue-900">â˜…</span> LANÃ‡AMENTO
                   </span>
                   <button onClick={(e) => { e.stopPropagation(); setShowBanner(false); }} className="text-blue-900/40 hover:text-blue-900 transition-colors">
                      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" className="size-4">
                        <path d="M6.28 5.22a.75.75 0 0 0-1.06 1.06L8.94 10l-3.72 3.72a.75.75 0 1 0 1.06 1.06L10 11.06l3.72 3.72a.75.75 0 1 0 1.06-1.06L11.06 10l3.72-3.72a.75.75 0 0 0-1.06-1.06L10 8.94 6.28 5.22Z" />
                      </svg>
                   </button>
                </div>
                <h3 className="text-xl font-black text-blue-900 leading-none mt-2 tracking-tight">LINHA BEATLES</h3>
                <p className="text-xs text-blue-800 font-semibold leading-relaxed max-w-[80%]">Yellow Submarine & Sgt. Pepper's disponÃ­veis!</p>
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
                      Ver CatÃ¡logo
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
                    placeholder="Nome, CNPJ ou CÃ³digo..."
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
                 <h3 className="text-xs font-bold text-slate-400 uppercase tracking-widest mb-3 ml-1">SugestÃµes de AÃ§Ã£o</h3>
                 <div className="space-y-2.5">
                    {[
                        { icon: "âœ¨", text: "Sugerir Oportunidade", prompt: "Analise o histÃ³rico de compras e me dÃª uma sugestÃ£o de venda para hoje." },
                        { icon: "ðŸ“¦", text: "Ofertar Produtos", prompt: "Baseado no histÃ³rico de compras e top produtos, sugira 3 itens especÃ­ficos para eu ofertar agora." },
                        { icon: "ðŸ“±", text: "Script WhatsApp", prompt: "Escreva um script curto de WhatsApp oferecendo os produtos que ele mais compra." }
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
                {!isOnline && <p className="text-[10px] text-amber-600 mt-2 font-medium bg-amber-50 px-2 py-1 rounded">Modo DemonstraÃ§Ã£o (Offline)</p>}
            </div>
          )}
        </div>
        <div className="p-4 border-t border-slate-100 flex flex-col gap-2 text-center">
            <p className="text-[10px] text-slate-300">Â© 2024 PHX Instrumentos</p>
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
                    placeholder={selectedClient ? `Pergunte sobre ${selectedClient.name} ou digite uma dÃºvida...` : "Selecione um cliente para comeÃ§ar..."}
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
            Powered by Gemini 2.5 Flash â€¢ Dados protegidos e criptografados
          </p>
        </div>
      </div>
    </div>
  );
};

export default App;
