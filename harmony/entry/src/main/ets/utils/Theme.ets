export class AppTheme {
  static readonly primary: string = '#C9522E';
  static readonly primaryDark: string = '#E57A52';
  static readonly sage: string = '#52796F';
  static readonly gold: string = '#C49345';

  static bg(dark: boolean): string {
    return dark ? '#151715' : '#F6F3EC';
  }

  static surface(dark: boolean): string {
    return dark ? '#20231F' : '#FFFDF8';
  }

  static surfaceRaised(dark: boolean): string {
    return dark ? '#292D27' : '#FFFFFF';
  }

  static text(dark: boolean): string {
    return dark ? '#F2EFE6' : '#252822';
  }

  static secondary(dark: boolean): string {
    return dark ? '#B5B8AD' : '#6F7469';
  }

  static muted(dark: boolean): string {
    return dark ? '#858B80' : '#9A9D92';
  }

  static line(dark: boolean): string {
    return dark ? '#363B33' : '#E8E2D6';
  }

  static soft(dark: boolean): string {
    return dark ? '#2C302A' : '#EFE9DD';
  }

  static primarySoft(dark: boolean): string {
    return dark ? '#3A2922' : '#F7E4DB';
  }

  static alpha(hex: string, opacity: number): string {
    const clean = hex.replace('#', '');
    const alpha = Math.round(Math.max(0, Math.min(1, opacity)) * 255)
      .toString(16).padStart(2, '0').toUpperCase();
    return `#${alpha}${clean.substring(0, 6).toUpperCase()}`;
  }

  static cardGradient(dark: boolean): [string, string] {
    return dark ? ['#262A24', '#1B1E1A'] : ['#FFFDF8', '#F2EBDD'];
  }
}
