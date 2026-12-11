import { ContentBlock, RouteParam, TipArticle } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { ContentBlockView } from '../components/ContentBlocks';

export interface ArticleParam extends RouteParam {
  id: number;
}

@Component
export struct ArticleDetailPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: ArticleParam = { id: 0 };
  @StorageProp('darkMode') dark: boolean = false;
  @State failed: boolean = false;

  get article(): TipArticle {
    return Format.article(this.param.id);
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  openArticle(id: number): void {
    AppNavigator.article(this.navStack, id);
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Stack() {
          Circle({ width: 40, height: 40 }).fill(AppTheme.surface(this.dark))
          AppIcon({ name: 'arrowLeft', iconSize: 20, color: AppTheme.text(this.dark) })
        }.onClick(() => this.navStack.pop())
        Text(this.article.category).fontSize(12).fontColor(AppTheme.primary).layoutWeight(1)
        Row({ space: 4 }) {
          Text('原文').fontSize(11).fontColor(AppTheme.secondary(this.dark))
          AppIcon({ name: 'external', iconSize: 13, color: AppTheme.secondary(this.dark) })
        }.onClick(() => AppStore.openExternal(Format.sourceUrl(this.article.sourcePath)))
      }.width('100%').padding({ left: 18, right: 18, top: 12, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 10 }) {
            Text(this.article.category).fontSize(10).letterSpacing(2).fontColor(AppTheme.sage)
            Text(this.article.title)
              .fontSize(34).lineHeight(43).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.text(this.dark)).width('100%')
            if (this.article.summary.length > 0) {
              Text(this.article.summary).fontSize(14).lineHeight(25)
                .fontColor(AppTheme.secondary(this.dark)).width('100%')
            }
          }.width('100%').alignItems(HorizontalAlign.Start).padding({ left: 22, right: 22, top: 16, bottom: 10 })

          if (this.article.cover && !this.failed) {
            Image($rawfile(`images/${this.article.cover}`))
              .width('100%').height(230).objectFit(ImageFit.Cover)
              .onError(() => { this.failed = true; })
              .borderRadius(20)
              .padding({ left: 20, right: 20 })
          }

          Column({ space: 4 }) {
            ForEach(this.article.blocks, (block: ContentBlock) => {
              ContentBlockView({
                block: block,
                recipeId: 0,
                showStepActions: false,
                onRecipe: (id: number) => this.openRecipe(id),
                onArticle: (id: number) => this.openArticle(id)
              })
            }, (block: ContentBlock) => block.id)
          }
          .width('100%').alignItems(HorizontalAlign.Start)
          .padding({ left: 22, right: 22, top: 8, bottom: 36 })

          Text('内容来自 HowToCook 开源社区，操作时请以安全与实际设备说明为准。')
            .fontSize(10).lineHeight(17).fontColor(AppTheme.muted(this.dark))
            .padding({ left: 22, right: 22, bottom: 30 })
        }
        .width('100%')
        .constraintSize({ maxWidth: 880 })
      }
      .layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
    }
    .width('100%').height('100%').backgroundColor(AppTheme.bg(this.dark))
  }
}
