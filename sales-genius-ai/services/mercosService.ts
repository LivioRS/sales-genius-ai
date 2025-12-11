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
