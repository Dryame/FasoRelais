export class WhatsappUtil {
  static share(text: string, url?: string): void {
    const full = url ? `${text} ${url}` : text;
    const link = `https://wa.me/?text=${encodeURIComponent(full)}`;
    window.open(link, '_blank', 'noopener');
  }
}
