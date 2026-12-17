/** 暗色推理主题色板与通用尺寸 */
export class Palette {
  static readonly BG: string = '#0B0F16';
  static readonly BG_GRADIENT_TOP: string = '#101724';
  static readonly BG_GRADIENT_BOTTOM: string = '#070A10';
  static readonly SURFACE: string = '#151C29';
  static readonly SURFACE_ALT: string = '#1C2535';
  static readonly SURFACE_HIGH: string = '#243046';
  static readonly GOLD: string = '#D4A64A';
  static readonly GOLD_SOFT: string = '#33D4A64A';
  static readonly TEAL: string = '#4FA3A5';
  static readonly PURPLE: string = '#9B7BD4';
  static readonly TEXT: string = '#F3EEE4';
  static readonly TEXT_SUB: string = '#A3ADBD';
  static readonly TEXT_DIM: string = '#6E7A8E';
  static readonly SUCCESS: string = '#62C08D';
  static readonly DANGER: string = '#E5727B';
  static readonly WARN: string = '#E0A458';
  static readonly BORDER: string = '#26334A';
  static readonly OVERLAY: string = '#CC05080D';
}

export class Metrics {
  static readonly PAGE_PADDING: number = 18;
  static readonly CARD_RADIUS: number = 18;
  static readonly CONTROL_RADIUS: number = 14;
}

/** 把 #RRGGBB 转成带透明度的 #AARRGGBB，用于风格统一的半透明底色 */
export function withAlpha(hex: string, alpha: number): string {
  const a: number = Math.max(0, Math.min(255, Math.round(alpha * 255)));
  let body: string = hex.startsWith('#') ? hex.substring(1) : hex;
  if (body.length === 8) {
    body = body.substring(2);
  }
  const head: string = ('0' + a.toString(16)).slice(-2);
  return '#' + head + body;
}