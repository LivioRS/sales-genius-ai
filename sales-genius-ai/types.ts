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
