const configuredNumber = (import.meta.env.VITE_WHATSAPP_NUMBER ?? '').replace(/\D/g, '');

export function getWhatsAppUrl(message: string): string {
  const text = encodeURIComponent(message);
  return configuredNumber
    ? `https://wa.me/${configuredNumber}?text=${text}`
    : `https://wa.me/?text=${text}`;
}

export const isWhatsAppConfigured = configuredNumber.length > 0;
