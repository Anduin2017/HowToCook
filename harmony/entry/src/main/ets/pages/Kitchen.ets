import { ARTICLES } from '../data/GeneratedContent';
import { TipArticle } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { PageHeader, SectionTitle } from '../components/Common';
import { LengthMetrics } from '@kit.ArkUI';

@Component
export struct KitchenPage {
  @Consume('navStack') navStack: NavPathStack;
  @StorageProp('darkMode') dark: boolean = false;
  @State tab: number = 0;
  @State ingredientIndex: number = 0;
  @State milliliters: number = 200;

  private readonly names: string[] = ['清水 / 牛奶', '食用油', '普通面粉', '大米'];
  private readonly densities: number[] = [1.0, 0.92, 0.53, 0.85];

  get grams(): number {
    return Math.round(this.milliliters * this.densities[this.ingredientIndex]);
  }

  openArticle(id: number): void {
    AppNavigator.article(this.navStack, id);
  }

  @Builder
  guideList() {
    Column({ space: 24 }) {
      Column({ space: 14 }) {
        Row({ space: 12 }) {
          Stack() {
            Circle({ width: 48, height: 48 }).fill(this.dark ? '#26332E' : '#E7EEE8')
            AppIcon({ name: 'book', iconSize: 24, color: AppTheme.sage })
          }
          Column({ space: 4 }) {
            Text('把基本功练扎实').fontSize(19).fontFamily('Cook Serif')
              .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
            Text(`${ARTICLES.length} 篇厨房准备、技巧与安全指南`).fontSize(11)
              .fontColor(AppTheme.secondary(this.dark))
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        }.width('100%')
        Text('先读安全，再练刀工与火候。所有教程均已离线保存。')
          .fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
      }
      .width('100%').alignItems(HorizontalAlign.Start).padding(18)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(20)

      ForEach(['厨房准备', '基础课堂', '进阶技巧'], (group: string) => {
        Column({ space: 12 }) {
          SectionTitle({ title: group })
          ForEach(ARTICLES.filter((article: TipArticle) => article.category === group), (article: TipArticle) => {
            Row({ space: 14 }) {
              Stack() {
                if (article.cover) {
                  Image($rawfile(`images/${article.cover}`))
                    .width('100%').height('100%').objectFit(ImageFit.Cover)
                } else {
                  Text(article.mark).fontSize(26).fontFamily('Cook Serif').fontColor(AppTheme.sage)
                }
              }
              .width(66).height(66).borderRadius(15).clip(true)
              .backgroundColor(AppTheme.soft(this.dark))
              Column({ space: 6 }) {
                Text(article.title).fontSize(16).fontWeight(FontWeight.Medium)
                  .fontColor(AppTheme.text(this.dark)).maxLines(1)
                Text(article.summary).fontSize(11).lineHeight(17)
                  .fontColor(AppTheme.secondary(this.dark)).maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              AppIcon({ name: 'arrowRight', iconSize: 16, color: AppTheme.muted(this.dark) })
            }
            .width('100%').padding(10)
            .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)
            .onClick(() => this.openArticle(article.id))
          }, (article: TipArticle) => `${article.id}`)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }, (group: string) => group)
    }.width('100%')
  }

  @Builder
  converter() {
    Column({ space: 20 }) {
      Column({ space: 8 }) {
        Text('毫升 ↔ 克').fontSize(24).fontFamily('Cook Serif')
          .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
        Text('不同食材密度不同，以下仅为家庭烹饪近似换算，不能替代厨房秤。')
          .fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
      }.alignItems(HorizontalAlign.Start).width('100%')

      Column({ space: 18 }) {
        Text('选择食材').fontSize(12).fontColor(AppTheme.secondary(this.dark)).width('100%')
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(9) } }) {
          ForEach(this.names, (name: string, index: number) => {
            Text(name)
              .fontSize(12)
              .fontColor(this.ingredientIndex === index ? Color.White : AppTheme.secondary(this.dark))
              .padding({ left: 13, right: 13, top: 9, bottom: 9 })
              .backgroundColor(this.ingredientIndex === index ? AppTheme.primary : AppTheme.soft(this.dark))
              .borderRadius(18)
              .onClick(() => { this.ingredientIndex = index; })
          }, (name: string) => name)
        }.width('100%')

        Row({ space: 12 }) {
          Column({ space: 5 }) {
            Text(`${this.milliliters}`).fontSize(38).fontFamily('Cook Serif')
              .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
            Text('毫升 ml').fontSize(12).fontColor(AppTheme.secondary(this.dark))
          }.layoutWeight(1).alignItems(HorizontalAlign.Center)
          AppIcon({ name: 'arrowRight', iconSize: 22, color: AppTheme.muted(this.dark) })
          Column({ space: 5 }) {
            Text(`${this.grams}`).fontSize(38).fontFamily('Cook Serif')
              .fontWeight(FontWeight.Bold).fontColor(AppTheme.primary)
            Text('克 g（约）').fontSize(12).fontColor(AppTheme.secondary(this.dark))
          }.layoutWeight(1).alignItems(HorizontalAlign.Center)
        }.width('100%').padding({ top: 12, bottom: 12 })

        Slider({ value: this.milliliters, min: 10, max: 1000, step: 10 })
          .selectedColor(AppTheme.primary)
          .trackColor(AppTheme.soft(this.dark))
          .blockColor(AppTheme.surface(this.dark))
          .onChange((value: number) => { this.milliliters = Math.round(value); })
        Row() {
          Text('10 ml').fontSize(10).fontColor(AppTheme.muted(this.dark))
          Blank()
          Text('1000 ml').fontSize(10).fontColor(AppTheme.muted(this.dark))
        }.width('100%')
      }
      .width('100%').padding(20)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(22)

      Column({ space: 12 }) {
        Text('常用量勺参考').fontSize(17).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark)).width('100%')
        this.measureRow('1 茶匙', '约 5 ml')
        this.measureRow('1 汤匙', '约 15 ml')
        this.measureRow('1 杯（家用量杯）', '约 240 ml')
        this.measureRow('食盐 / 糖', '密度差异较大，建议称重')
      }
      .width('100%').padding(18)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(20)

      Text('密度取值：水/牛奶约 1.00，食用油约 0.92，面粉约 0.53，大米约 0.85 g/ml。不同品牌、装填与紧实程度会造成明显误差。')
        .fontSize(10).lineHeight(18).fontColor(AppTheme.muted(this.dark))
    }.width('100%').alignItems(HorizontalAlign.Start)
  }

  @Builder
  measureRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(13).fontColor(AppTheme.secondary(this.dark)).layoutWeight(1)
      Text(value).fontSize(13).fontColor(AppTheme.text(this.dark))
    }.width('100%').padding({ top: 8, bottom: 8 })
    .border({ width: { bottom: 0.5 }, color: AppTheme.line(this.dark) })
  }

  build() {
    Column({ space: 18 }) {
      PageHeader({ eyebrow: 'KITCHEN NOTES', title: '厨房工具箱', subtitle: '掌握方法，也掌握火候与分量。' })
      Row({ space: 22 }) {
        this.tabItem('厨房指南', 0)
        this.tabItem('单位换算', 1)
      }.width('100%')
      Scroll() {
        if (this.tab === 0) {
          this.guideList()
        } else {
          this.converter()
        }
      }.layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
    }
    .width('100%').height('100%')
    .constraintSize({ maxWidth: 1040 })
    .padding({ left: 20, right: 20, top: 14, bottom: 12 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 7 }) {
      Text(title).fontSize(14)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
      Divider().width(26).strokeWidth(3).color(this.tab === index ? AppTheme.primary : Color.Transparent).borderRadius(2)
    }.onClick(() => { this.tab = index; })
  }
}
