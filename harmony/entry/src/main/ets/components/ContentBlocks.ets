import { ContentBlock, LinkInfo, RecipeImage } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from './AppIcon';
import { LengthMetrics } from '@kit.ArkUI';

@Component
export struct BlockImageView {
  @Prop image: RecipeImage;
  @Prop compact: boolean = false;
  @State failed: boolean = false;
  @State preview: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;

  @Builder
  fullPreview() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column()
        .width('100%').height('100%')
        .backgroundColor('#F211130F')
        .onClick(() => { this.preview = false; })
      Image($rawfile(`images/${this.image.src}`))
        .width('94%')
        .objectFit(ImageFit.Contain)
        .borderRadius(12)
      Stack() {
        Circle({ width: 42, height: 42 }).fill('#33FFFFFF')
        AppIcon({ name: 'close', iconSize: 22, color: '#FFFFFF' })
      }
      .margin({ top: 54, right: 22 })
      .onClick(() => { this.preview = false; })
    }
    .width('100%').height('100%')
  }

  build() {
    Column({ space: 7 }) {
      if (!this.failed) {
        Image($rawfile(`images/${this.compact ? this.image.thumb : this.image.src}`))
          .width('100%')
          .aspectRatio(this.compact ? 1.7 : 1.45)
          .objectFit(ImageFit.Cover)
          .borderRadius(14)
          .backgroundColor(AppTheme.soft(this.dark))
          .onError(() => { this.failed = true; })
          .onClick(() => { this.preview = true; })
      }
      if (this.image.caption.length > 0 && !this.compact) {
        Text(this.image.caption)
          .fontSize(11).lineHeight(17).fontColor(AppTheme.muted(this.dark))
      }
    }
    .width('100%')
    .bindContentCover(this.preview, this.fullPreview(), {
      modalTransition: ModalTransition.ALPHA,
      backgroundColor: Color.Transparent,
      onDisappear: () => { this.preview = false; }
    })
  }
}

@Component
export struct ContentBlockView {
  @Prop block: ContentBlock;
  @Prop recipeId: number = 0;
  @Prop showStepActions: boolean = true;
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('completedSteps') completed: string[] = [];
  onRecipe: (id: number) => void = () => {};
  onArticle: (id: number) => void = () => {};
  onTimer: (minutes: number, label: string) => void = () => {};

  get done(): boolean {
    return AppStore.isStepDone(this.completed, this.recipeId, this.block.id);
  }

  @Builder
  linkChips() {
    if (this.block.links.length > 0) {
      Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(7), cross: LengthMetrics.vp(7) } }) {
        ForEach(this.block.links, (link: LinkInfo, index: number) => {
          Row({ space: 4 }) {
            Text(link.label).fontSize(11).fontColor(AppTheme.primary)
            AppIcon({ name: 'arrowRight', iconSize: 11, color: AppTheme.primary })
          }
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(12)
          .onClick(() => {
            if (link.recipeId > 0) {
              this.onRecipe(link.recipeId);
            } else if (link.articleId > 0) {
              this.onArticle(link.articleId);
            } else if (/^https:\/\//.test(link.target) || /^http:\/\//.test(link.target)) {
              AppStore.openExternal(link.target).catch(() => {});
            }
          })
        }, (link: LinkInfo, index: number) => `${link.target}-${index}`)
      }
      .width('100%')
      .margin({ top: 7 })
    }
  }

  @Builder
  imageList() {
    if (this.block.images.length > 0) {
      Column({ space: 9 }) {
        ForEach(this.block.images, (image: RecipeImage) => {
          BlockImageView({ image: image })
        }, (image: RecipeImage) => image.src)
      }.width('100%').margin({ top: 10 })
    }
  }

  @Builder
  timerChips() {
    if (this.showStepActions) {
      Row({ space: 7 }) {
        ForEach(Format.extractMinutes(this.block.text), (minutes: number) => {
          Row({ space: 4 }) {
            AppIcon({ name: 'timer', iconSize: 12, color: AppTheme.sage })
            Text(`定时 ${minutes} 分钟`).fontSize(10).fontColor(AppTheme.sage)
          }
          .padding({ left: 8, right: 8, top: 5, bottom: 5 })
          .backgroundColor(this.dark ? '#26332E' : '#E7EEE8').borderRadius(12)
          .onClick(() => this.onTimer(minutes, this.block.text))
        }, (minutes: number) => `${this.block.id}-timer-${minutes}`)
      }.margin({ top: 9 })
    }
  }

  @Builder
  tableView() {
    Scroll() {
      Column() {
        ForEach(this.block.rows, (row: string[], rowIndex: number) => {
          Row() {
            ForEach(row, (cell: string) => {
              Text(cell)
                .fontSize(12)
                .lineHeight(18)
                .fontWeight(rowIndex === 0 ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(rowIndex === 0 ? AppTheme.text(this.dark) : AppTheme.secondary(this.dark))
                .padding(10)
                .width(150)
                .maxLines(6)
            }, (cell: string, cellIndex: number) => `${rowIndex}-cell-${cellIndex}-${cell}`)
          }
          .backgroundColor(rowIndex === 0 ? AppTheme.soft(this.dark) : Color.Transparent)
          .width('100%')
        }, (row: string[], rowIndex: number) => `row-${rowIndex}`)
      }
      .alignItems(HorizontalAlign.Start)
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Auto)
    .width('100%')
    .borderRadius(14)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .margin({ bottom: 8 })
  }

  build() {
    if (this.block.kind === 'heading') {
      Text(this.block.text)
        .fontSize(this.block.level >= 2 ? 19 : 16)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
        .width('100%')
        .margin({ top: 14, bottom: 3 })
    } else if (this.block.kind === 'table') {
      this.tableView()
    } else if (this.block.kind === 'step') {
      Row({ space: 13 }) {
        Column() {
          if (this.done) {
            Stack() {
              Circle({ width: 32, height: 32 }).fill(AppTheme.sage)
              AppIcon({ name: 'check', iconSize: 18, color: '#FFFFFF' })
            }
          } else {
            Text(String(this.block.number))
              .fontSize(14).fontWeight(FontWeight.Medium).fontColor(AppTheme.primary)
              .width(32).height(32).textAlign(TextAlign.Center)
              .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(16)
          }
        }
        .width(32)
        .onClick(() => {
          animateTo({ duration: 240, curve: Curve.EaseOut }, () => {
            AppStore.toggleStep(this.recipeId, this.block.id);
          });
        })

        Column({ space: 4 }) {
          Text(this.block.text)
            .fontSize(15)
            .lineHeight(25)
            .fontColor(this.done ? AppTheme.muted(this.dark) : AppTheme.text(this.dark))
            .decoration({ type: this.done ? TextDecorationType.LineThrough : TextDecorationType.None, color: AppTheme.muted(this.dark) })
            .width('100%')
          this.timerChips()
          this.linkChips()
          this.imageList()
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
      .padding({ top: 12, bottom: 12 })
      .opacity(this.done ? 0.72 : 1)
    } else if (this.block.kind === 'bullet' || this.block.kind === 'ordered') {
      Row({ space: 10 }) {
        if (this.block.kind === 'bullet') {
          Circle({ width: 5, height: 5 }).fill(AppTheme.primary).margin({ top: 10 })
        } else {
          Text(`${this.block.number}.`).fontSize(13).fontColor(AppTheme.primary).width(20)
        }
        Column({ space: 3 }) {
          Text(this.block.text)
            .fontSize(14).lineHeight(23).fontColor(AppTheme.secondary(this.dark)).width('100%')
          this.linkChips()
          this.imageList()
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
      .padding({ left: this.block.level * 18, top: 5, bottom: 5 })
    } else {
      Column({ space: 4 }) {
        Text(this.block.text)
          .fontSize(14)
          .lineHeight(24)
          .fontColor(this.block.kind === 'quote' ? AppTheme.sage : AppTheme.secondary(this.dark))
          .width('100%')
          .padding(this.block.kind === 'quote' ? 13 : 0)
          .backgroundColor(this.block.kind === 'quote' ? (this.dark ? '#26332E' : '#E7EEE8') : Color.Transparent)
          .borderRadius(12)
        this.linkChips()
        this.imageList()
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 5, bottom: 5 })
    }
  }
}
