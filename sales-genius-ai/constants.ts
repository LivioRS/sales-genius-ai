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
    notes: 'Cliente focado em itens de lifestyle e decoraÃ§Ã£o musical.'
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
    notes: 'Atrasou Ãºltimo boleto. Aguardando regularizaÃ§Ã£o financeira.'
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
