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
    const item = sale['DescriÃ§Ã£o do item'] || 'Item sem descriÃ§Ã£o';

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
    name: clientRow['Nome Cliente'] || clientRow['RazÃ£o Social'] || clientRow['nome'] || 'Desconhecido',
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
      let searchFilter = `"Nome Cliente".ilike.%${term}%,"RazÃ£o Social".ilike.%${term}%,"Codigo".ilike.%${term}%,"Codigo Cliente".ilike.%${term}%,"CNPJ".ilike.%${term}%`;
      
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
      console.error('âŒ Falha na conexÃ£o ou query:', err);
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
