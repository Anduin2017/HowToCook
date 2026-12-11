function iconPath(name: string): string {
  switch (name) {
    case 'home': return 'M3 10.5 12 3l9 7.5M5.5 9v11h13V9M9 20v-6h6v6';
    case 'grid': return 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z';
    case 'search': return 'M10.5 4a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13ZM15.5 15.5 21 21';
    case 'heart': return 'M20.8 4.8a5.5 5.5 0 0 0-7.8 0L12 5.9l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.4a5.5 5.5 0 0 0 0-7.8Z';
    case 'timer': return 'M9 2h6M12 2v3M18.4 5.6l1.4-1.4M12 5a8 8 0 1 0 0 16 8 8 0 0 0 0-16ZM12 9v4.5l3 1.8';
    case 'arrowLeft': return 'M20 12H4M10 6l-6 6 6 6';
    case 'arrowRight': return 'M4 12h16M14 6l6 6-6 6';
    case 'close': return 'M6 6l12 12M18 6 6 18';
    case 'check': return 'm5 12.5 4.2 4.2L19 6.8';
    case 'pot': return 'M4 10h16v4a7 7 0 0 1-7 7h-2a7 7 0 0 1-7-7v-4ZM2 10h20M7 6c0-1 1-1 1-2M12 6c0-1 1-1 1-2M17 6c0-1 1-1 1-2';
    case 'book': return 'M4 4.5A2.5 2.5 0 0 1 6.5 2H20v17H6.5A2.5 2.5 0 0 0 4 21.5v-17ZM4 19a2.5 2.5 0 0 1 2.5-2H20M8 6h8M8 10h6';
    case 'shuffle': return 'M3 7h3c5 0 7 10 12 10h3M17 14l4 3-4 3M3 17h3c2.2 0 3.8-2 5.2-4.4M13.5 8.4C14.8 6.6 16.2 7 18 7h3M17 4l4 3-4 3';
    case 'sun': return 'M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4M12 7a5 5 0 1 0 0 10 5 5 0 0 0 0-10Z';
    case 'moon': return 'M20.5 14.2A8.5 8.5 0 0 1 9.8 3.5 8.5 8.5 0 1 0 20.5 14.2Z';
    case 'clock': return 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18ZM12 7v5l3.5 2';
    case 'users': return 'M16 20v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 10a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM22 20v-2a4 4 0 0 0-3-3.9M16 2.2a4 4 0 0 1 0 7.6';
    case 'flame': return 'M12 22c4 0 7-2.8 7-6.8 0-3.1-1.8-5.7-4.2-8.2C13.3 5.4 12.5 3.4 12.7 2c-3 1.7-4.4 4.5-4.2 7.1-1-.8-1.6-1.8-1.8-2.8C5 8.4 5 11 5 13.2 5 18.5 8 22 12 22ZM12 22c1.8 0 3.2-1.5 3.2-3.4 0-1.5-.9-2.8-2.2-4.1-.6-.6-1-1.3-1.1-2-1.3 1-2.8 2.7-2.8 4.5 0 .4 0 .8.1 1.2';
    case 'list': return 'M9 6h12M9 12h12M9 18h12M3 6h.01M3 12h.01M3 18h.01';
    case 'info': return 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18ZM12 11v6M12 7h.01';
    case 'external': return 'M14 4h6v6M20 4l-9 9M18 13v6a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h6';
    case 'reset': return 'M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5';
    case 'minus': return 'M5 12h14';
    case 'plus': return 'M12 5v14M5 12h14';
    case 'trash': return 'M4 7h16M9 7V4h6v3M6 7l1 14h10l1-14M10 11v6M14 11v6';
    case 'sparkle': return 'm12 3 1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3ZM19 16l.8 2.2L22 19l-2.2.8L19 22l-.8-2.2L16 19l2.2-.8L19 16Z';
    case 'chevronDown': return 'm6 9 6 6 6-6';
    case 'image': return 'M3 4h18v16H3zM3 15l5-5 4 4 3-3 6 6M8 8.5h.01';
    default: return 'M4 10h16v4a7 7 0 0 1-7 7h-2a7 7 0 0 1-7-7v-4ZM2 10h20';
  }
}

@Component
export struct AppIcon {
  @Prop name: string = 'pot';
  @Prop iconSize: number = 22;
  @Prop color: string = '#252822';
  @Prop filled: boolean = false;

  build() {
    Stack() {
      Path()
        .commands(iconPath(this.name))
        .fill(this.filled ? this.color : '#00000000')
        .stroke(this.color)
        .strokeWidth(this.filled ? 1.2 : 1.75)
        .strokeLineCap(LineCapStyle.Round)
        .strokeLineJoin(LineJoinStyle.Round)
        .width(this.iconSize)
        .height(this.iconSize)
    }
    .width(this.iconSize)
    .height(this.iconSize)
    .alignContent(Alignment.Center)
  }
}
