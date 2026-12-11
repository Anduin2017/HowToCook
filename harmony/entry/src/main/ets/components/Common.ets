import { CategoryInfo } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from './AppIcon';

@Component
export struct Pill {
  @Prop text: string = '';
  @Prop color: string = '#6F7469';
  @Prop filled: boolean = false;
  @Prop small: boolean = false;

  build() {
    Text(this.text)
      .fontSize(this.small ? 10 : 12)
      .fontColor(this.filled ? '#FFFFFF' : this.color)
      .fontWeight(this.filled ? FontWeight.Medium : FontWeight.Normal)
      .padding({ left: this.small ? 8 : 11, right: this.small ? 8 : 11, top: this.small ? 4 : 6, bottom: this.small ? 4 : 6 })
      .backgroundColor(this.filled ? this.color : AppTheme.alpha(this.color, 0.08))
      .borderRadius(20)
      .maxLines(1)
  }
}

@Component
export struct SectionTitle {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Row() {
      Column({ space: 5 }) {
        Text(this.title)
          .fontSize(23)
          .fontFamily('Cook Serif')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.text(this.dark))
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(12)
            .fontColor(AppTheme.secondary(this.dark))
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.actionText.length > 0) {
        Row({ space: 3 }) {
          Text(this.actionText).fontSize(12).fontColor(AppTheme.secondary(this.dark))
          AppIcon({ name: 'arrowRight', iconSize: 14, color: AppTheme.secondary(this.dark) })
        }
        .padding({ bottom: 4 })
        .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Bottom)
  }
}

@Component
export struct CategoryMark {
  @Prop category: CategoryInfo = {
    key: 'all', name: '家常', english: 'HOME', mark: '食', color: '#8A7962', description: '家常味道'
  };
  @Prop markSize: number = 46;
  @Prop radius: number = 16;

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 135,
          colors: [[this.category.color, 0.0], [AppTheme.alpha(this.category.color, 0.72), 1.0]]
        })
      Circle({ width: this.markSize * 2.4, height: this.markSize * 2.4 })
        .fill('#0DFFFFFF')
        .position({ x: '52%', y: '-28%' })
      Text(this.category.mark)
        .fontSize(this.markSize)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFF9ED')
        .opacity(0.92)
      Text(this.category.english)
        .fontSize(8)
        .letterSpacing(2)
        .fontColor('#80FFFFFF')
        .position({ x: 12, y: 10 })
    }
    .clip(true)
    .borderRadius(this.radius)
  }
}

@Component
export struct EmptyState {
  @Prop icon: string = 'pot';
  @Prop title: string = '这里还空着';
  @Prop message: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Column({ space: 14 }) {
      Stack() {
        Circle({ width: 92, height: 92 }).fill(AppTheme.soft(this.dark))
        AppIcon({ name: this.icon, iconSize: 38, color: AppTheme.muted(this.dark) })
      }
      Text(this.title)
        .fontSize(19)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
      if (this.message.length > 0) {
        Text(this.message)
          .fontSize(13)
          .lineHeight(21)
          .textAlign(TextAlign.Center)
          .fontColor(AppTheme.secondary(this.dark))
          .constraintSize({ maxWidth: 280 })
      }
      if (this.actionText.length > 0) {
        Text(this.actionText)
          .fontSize(13)
          .fontColor(Color.White)
          .padding({ left: 22, right: 22, top: 11, bottom: 11 })
          .backgroundColor(AppTheme.primary)
          .borderRadius(24)
          .margin({ top: 4 })
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .padding({ left: 32, right: 32, top: 64, bottom: 64 })
    .justifyContent(FlexAlign.Center)
  }
}

@Component
export struct PageHeader {
  @Prop eyebrow: string = '';
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Column({ space: 7 }) {
      if (this.eyebrow.length > 0) {
        Text(this.eyebrow)
          .fontSize(10)
          .letterSpacing(2.4)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.primary)
      }
      Text(this.title)
        .fontSize(32)
        .lineHeight(40)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(13)
          .lineHeight(20)
          .fontColor(AppTheme.secondary(this.dark))
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }
}
