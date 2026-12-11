import { CATEGORIES, RECIPES, ARTICLES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, TipArticle } from '../models/Models';
import { Format } from '../utils/Format';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppStore } from '../utils/Store';
import { AppIcon } from '../components/AppIcon';
import { SectionTitle, PageHeader, CategoryMark } from '../components/Common';
import { HeroRecipeCard, RecipeCard } from '../components/RecipeCards';

@Component
export struct HomePage {
  @Consume('navStack') navStack: NavPathStack;
  @Consume('goSearch') goSearch: () => void;
  @Consume('goKitchen') goKitchen: () => void;
  @StorageProp('darkMode') dark: boolean = false;
  @State rolling: boolean = false;
  @State reveal: boolean = false;
  @State pickSeed: number = 0;

  get featuredIds(): number[] {
    const ids = RECIPES.filter((item: Recipe) => item.featured).map((item: Recipe) => item.id);
    if (ids.length > 0) {
      return ids;
    }
    return RECIPES.filter((item: Recipe) => item.cover.length > 0).slice(0, 12).map((item: Recipe) => item.id);
  }

  get dailyId(): number {
    const now = new Date();
    const day = Math.floor(now.getTime() / 86400000);
    const ids = this.featuredIds;
    return ids[day % ids.length];
  }

  get quickPicks(): number[] {
    const now = new Date();
    const seed = now.getDate() + this.pickSeed * 13;
    const withImages = RECIPES.filter((item: Recipe) => item.cover.length > 0);
    const result: number[] = [];
    let offset = 0;
    while (result.length < 6 && offset < withImages.length) {
      const index = (seed * 7 + offset * 47) % withImages.length;
      const id = withImages[index].id;
      if (!result.includes(id)) {
        result.push(id);
      }
      offset += 1;
    }
    return result;
  }

  get greeting(): string {
    const hour = new Date().getHours();
    if (hour < 6) {
      return '夜深了，也别亏待自己';
    }
    if (hour < 11) {
      return '早上好，好好吃一顿';
    }
    if (hour < 14) {
      return '中午了，今天吃点什么';
    }
    if (hour < 18) {
      return '下午好，准备今晚的灵感';
    }
    return '晚饭时间，给生活添点烟火';
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  openCategory(key: string, title: string): void {
    AppNavigator.category(this.navStack, key, title);
  }

  build() {
    Scroll() {
      Column({ space: 28 }) {
        Row() {
          Column({ space: 3 }) {
            Text('HOW TO COOK · 家常厨房')
              .fontSize(9).letterSpacing(2).fontColor(AppTheme.primary)
            Text(this.greeting)
              .fontSize(14).fontColor(AppTheme.secondary(this.dark))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Stack() {
            Circle({ width: 40, height: 40 }).fill(AppTheme.surface(this.dark))
            AppIcon({ name: this.dark ? 'moon' : 'sun', iconSize: 19, color: AppTheme.secondary(this.dark) })
          }
          .onClick(() => AppStore.setDark(!this.dark))
        }
        .width('100%')

        Column({ space: 18 }) {
          PageHeader({ title: '今天做点好的。', subtitle: `${RECIPES.length} 道经过整理的家常菜谱，陪你从备菜到上桌。` })
          Row({ space: 10 }) {
            AppIcon({ name: 'search', iconSize: 19, color: AppTheme.muted(this.dark) })
            Text('搜索菜名、食材，例如「番茄 鸡蛋」')
              .fontSize(13).fontColor(AppTheme.muted(this.dark)).layoutWeight(1)
            Text('搜索')
              .fontSize(11).fontColor(AppTheme.primary)
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(14)
          }
          .width('100%')
          .height(50)
          .padding({ left: 16, right: 14 })
          .backgroundColor(AppTheme.surface(this.dark))
          .borderRadius(17)
          .border({ width: 0.6, color: AppTheme.line(this.dark) })
          .onClick(() => this.goSearch())
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        HeroRecipeCard({ recipeId: this.dailyId, onOpen: (id: number) => this.openRecipe(id) })

        Row({ space: 12 }) {
          Column({ space: 7 }) {
            Row() {
              AppIcon({ name: 'shuffle', iconSize: 20, color: AppTheme.primary })
              Blank()
              AppIcon({ name: 'arrowRight', iconSize: 16, color: AppTheme.secondary(this.dark) })
            }.width('100%')
            Text('随机选一道').fontSize(16).fontWeight(FontWeight.Medium).fontColor(AppTheme.text(this.dark))
            Text('选择困难症救星').fontSize(11).fontColor(AppTheme.secondary(this.dark))
          }
          .layoutWeight(1).alignItems(HorizontalAlign.Start).padding(16)
          .height(126)
          .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(20)
          .scale({ x: this.rolling ? 0.97 : 1, y: this.rolling ? 0.97 : 1 })
          .onClick(() => this.randomRecipe())

          Column({ space: 7 }) {
            Row() {
              AppIcon({ name: 'timer', iconSize: 20, color: AppTheme.sage })
              Blank()
              AppIcon({ name: 'arrowRight', iconSize: 16, color: AppTheme.secondary(this.dark) })
            }.width('100%')
            Text('厨房计时器').fontSize(16).fontWeight(FontWeight.Medium).fontColor(AppTheme.text(this.dark))
            Text('火候与等待，从容掌握').fontSize(11).fontColor(AppTheme.secondary(this.dark))
          }
          .layoutWeight(1).alignItems(HorizontalAlign.Start).padding(16)
          .height(126)
          .backgroundColor(this.dark ? '#26332E' : '#E7EEE8').borderRadius(20)
          .onClick(() => this.goKitchen())
        }
        .width('100%')

        Column({ space: 15 }) {
          SectionTitle({ title: '按口味逛逛', subtitle: '从今天想吃的类型开始', actionText: '全部菜谱', onAction: () => {
            this.openCategory('all', '全部菜谱');
          } })
          List({ space: 12 }) {
            ForEach(CATEGORIES, (category: CategoryInfo) => {
              ListItem() {
                Column({ space: 9 }) {
                  CategoryMark({ category: category, markSize: 30, radius: 15 })
                    .width(64).height(64)
                  Text(category.name).fontSize(12).fontColor(AppTheme.text(this.dark))
                  Text(`${this.countCategory(category.key)} 道`).fontSize(9).fontColor(AppTheme.muted(this.dark))
                }
                .width(76)
                .onClick(() => this.openCategory(category.key, category.name))
              }
            }, (category: CategoryInfo) => category.key)
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(112)
        }
        .width('100%')

        Column({ space: 16 }) {
          SectionTitle({ title: '最近值得做', subtitle: '从真实步骤与图片中挑选', actionText: '换一批', onAction: () => {
            this.reveal = false;
            setTimeout(() => {
              this.refreshPicks();
            }, 120);
          } })
          if (this.reveal) {
            GridRow({ columns: 12, gutter: { x: 14, y: 16 } }) {
              ForEach(this.quickPicks, (id: number, index: number) => {
                GridCol({ span: { xs: 12, sm: 6, md: 4, lg: 3 } }) {
                  RecipeCard({ recipeId: id, index: index, onOpen: (recipeId: number) => this.openRecipe(recipeId) })
                }
              }, (id: number) => `${id}-${this.pickSeed}`)
            }
            .width('100%')
          }
        }
        .width('100%')

        Column({ space: 15 }) {
          SectionTitle({ title: '厨房基本功', subtitle: '刀工、火候与食品安全' })
          ForEach(ARTICLES.slice(0, 3), (article: TipArticle) => {
            Row({ space: 14 }) {
              Stack() {
                if (article.cover) {
                  Image($rawfile(`images/${article.cover}`))
                    .width('100%').height('100%').objectFit(ImageFit.Cover)
                } else {
                  Text(article.mark).fontSize(28).fontFamily('Cook Serif').fontColor(AppTheme.sage)
                }
              }
              .width(72).height(72).backgroundColor(AppTheme.soft(this.dark)).borderRadius(16).clip(true)
              Column({ space: 6 }) {
                Text(article.category).fontSize(10).fontColor(AppTheme.sage)
                Text(article.title).fontSize(16).fontWeight(FontWeight.Medium)
                  .fontColor(AppTheme.text(this.dark)).maxLines(1)
                Text(article.summary).fontSize(11).fontColor(AppTheme.secondary(this.dark))
                  .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start)
              AppIcon({ name: 'arrowRight', iconSize: 17, color: AppTheme.muted(this.dark) })
            }
            .width('100%')
            .padding(10)
            .backgroundColor(AppTheme.surface(this.dark))
            .borderRadius(18)
            .onClick(() => AppNavigator.article(this.navStack, article.id))
          }, (article: TipArticle) => `${article.id}`)
          Text('查看全部厨房指南')
            .fontSize(12).fontColor(AppTheme.primary)
            .width('100%').textAlign(TextAlign.Center).padding(10)
            .onClick(() => this.goKitchen())
        }
        .width('100%')

        Row({ space: 8 }) {
          AppIcon({ name: 'book', iconSize: 14, color: AppTheme.muted(this.dark) })
          Text(`内容来自 HowToCook 开源社区 · 共 ${RECIPES.length} 道菜谱`)
            .fontSize(10).fontColor(AppTheme.muted(this.dark))
        }
        .width('100%').justifyContent(FlexAlign.Center).padding({ top: 4, bottom: 12 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 28 })
      .constraintSize({ maxWidth: 1180 })
    }
    .width('100%').height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .backgroundColor(AppTheme.bg(this.dark))
    .onAppear(() => { this.reveal = true; })
  }

  refreshPicks(): void {
    this.pickSeed += 1;
    this.reveal = true;
  }

  countCategory(key: string): number {
    return RECIPES.filter((item: Recipe) => item.category === key).length;
  }

  randomRecipe(): void {
    animateTo({ duration: 160 }, () => { this.rolling = true; });
    const id = RECIPES[Math.floor(Math.random() * RECIPES.length)].id;
    setTimeout(() => {
      animateTo({ duration: 200 }, () => { this.rolling = false; });
      this.openRecipe(id);
    }, 180);
  }

}
