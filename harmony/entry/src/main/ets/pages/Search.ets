import { RECIPES } from '../data/GeneratedContent';
import { Recipe } from '../models/Models';
import { AppStore } from '../utils/Store';
import { RecipeDataSource } from '../utils/RecipeDataSource';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { LengthMetrics } from '@kit.ArkUI';
import { EmptyState, PageHeader } from '../components/Common';
import { RecipeRow } from '../components/RecipeCards';

@Component
export struct SearchPage {
  @Consume('navStack') navStack: NavPathStack;
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('recentSearches') recent: string[] = [];
  @State query: string = '';
  @State submitted: boolean = false;
  @State resultCount: number = 0;
  private source: RecipeDataSource = new RecipeDataSource([]);
  private readonly suggestions: string[] = ['西红柿', '鸡蛋', '牛肉', '土豆', '空气炸锅', '豆腐', '汤'];

  search(value: string): void {
    this.query = value;
    const terms = value.trim().toLowerCase().split(/\s+/).filter((term: string) => term.length > 0);
    if (terms.length === 0) {
      this.source.reset([]);
      this.resultCount = 0;
      return;
    }
    const matched = RECIPES.filter((recipe: Recipe) => terms.every((term: string) => recipe.search.includes(term)));
    matched.sort((a: Recipe, b: Recipe) => {
      const aName = a.name.toLowerCase().includes(terms[0]) ? 0 : 1;
      const bName = b.name.toLowerCase().includes(terms[0]) ? 0 : 1;
      if (aName !== bName) {
        return aName - bName;
      }
      return b.featured === a.featured ? b.id - a.id : (b.featured ? 1 : -1);
    });
    this.resultCount = matched.length;
    this.source.reset(matched.map((recipe: Recipe) => recipe.id));
  }

  openRecipe(id: number): void {
    AppStore.addRecentSearch(this.query);
    AppNavigator.recipe(this.navStack, id);
  }

  build() {
    Column({ space: 18 }) {
      PageHeader({ eyebrow: 'FIND YOUR DISH', title: '想找点什么？', subtitle: '菜名、手边食材，甚至一个步骤关键词都可以。' })

      Row({ space: 10 }) {
        AppIcon({ name: 'search', iconSize: 20, color: AppTheme.primary })
        TextInput({ text: this.query, placeholder: '试试「番茄 鸡蛋」或「空气炸锅」' })
          .layoutWeight(1)
          .backgroundColor(Color.Transparent)
          .fontSize(14)
          .fontColor(AppTheme.text(this.dark))
          .placeholderColor(AppTheme.muted(this.dark))
          .caretColor(AppTheme.primary)
          .onChange((value: string) => {
            this.submitted = false;
            this.search(value);
          })
          .onSubmit(() => {
            this.submitted = true;
            AppStore.addRecentSearch(this.query);
          })
        if (this.query.length > 0) {
          AppIcon({ name: 'close', iconSize: 17, color: AppTheme.muted(this.dark) })
            .onClick(() => this.search(''))
        }
      }
      .width('100%').height(54).padding({ left: 16, right: 14 })
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)
      .border({ width: 1, color: this.query.length > 0 ? AppTheme.alpha(AppTheme.primary, 0.4) : AppTheme.line(this.dark) })

      if (this.query.trim().length === 0) {
        Scroll() {
          Column({ space: 28 }) {
            if (this.recent.length > 0) {
              Column({ space: 14 }) {
                Row() {
                  Text('最近搜索').fontSize(16).fontWeight(FontWeight.Medium)
                    .fontColor(AppTheme.text(this.dark)).layoutWeight(1)
                  Row({ space: 4 }) {
                    AppIcon({ name: 'trash', iconSize: 13, color: AppTheme.muted(this.dark) })
                    Text('清空').fontSize(11).fontColor(AppTheme.muted(this.dark))
                  }.onClick(() => AppStore.clearRecentSearches())
                }.width('100%')
                Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(10) } }) {
                  ForEach(this.recent, (item: string) => {
                    Text(item)
                      .fontSize(12).fontColor(AppTheme.secondary(this.dark))
                      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)
                      .onClick(() => this.search(item))
                  }, (item: string) => item)
                }.width('100%')
              }.width('100%')
            }

            Column({ space: 14 }) {
              Text('大家都在找').fontSize(16).fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.text(this.dark)).width('100%')
              Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(10) } }) {
                ForEach(this.suggestions, (item: string, index: number) => {
                  Row({ space: 7 }) {
                    Text(String(index + 1).padStart(2, '0'))
                      .fontSize(9).fontColor(index < 3 ? AppTheme.primary : AppTheme.muted(this.dark))
                    Text(item).fontSize(13).fontColor(AppTheme.text(this.dark))
                  }
                  .padding({ left: 13, right: 15, top: 10, bottom: 10 })
                  .backgroundColor(index < 3 ? AppTheme.primarySoft(this.dark) : AppTheme.surface(this.dark))
                  .borderRadius(16)
                  .onClick(() => this.search(item))
                }, (item: string) => item)
              }.width('100%')
            }.width('100%')

            Column({ space: 12 }) {
              Row({ space: 8 }) {
                AppIcon({ name: 'sparkle', iconSize: 17, color: AppTheme.gold })
                Text('搜索小提示').fontSize(13).fontWeight(FontWeight.Medium)
                  .fontColor(AppTheme.text(this.dark))
              }
              Text('多个关键词用空格隔开，会同时匹配。比如「牛肉 土豆」可以找到同时包含两种食材的菜谱。')
                .fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
            }
            .alignItems(HorizontalAlign.Start).width('100%').padding(18)
            .backgroundColor(AppTheme.soft(this.dark)).borderRadius(18)
          }
          .width('100%')
          .padding({ bottom: 24 })
        }
        .layoutWeight(1).scrollBar(BarState.Off)
      } else if (this.resultCount === 0) {
        EmptyState({
          icon: 'search', title: `没有找到「${this.query}」`,
          message: '试试减少关键词，或搜索更常见的食材名称。',
          actionText: '清空搜索', onAction: () => this.search('')
        })
      } else {
        Row() {
          Text(`找到 ${this.resultCount} 道菜`).fontSize(12).fontColor(AppTheme.secondary(this.dark)).layoutWeight(1)
          Text('按菜名与相关度排序').fontSize(10).fontColor(AppTheme.muted(this.dark))
        }.width('100%')
        List({ space: 12 }) {
          LazyForEach(this.source, (id: number) => {
            ListItem() {
              RecipeRow({ recipeId: id, onOpen: (recipeId: number) => this.openRecipe(recipeId) })
            }
          }, (id: number) => `${id}-${this.query}`)
        }
        .layoutWeight(1).width('100%').scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%')
    .padding({ left: 20, right: 20, top: 14, bottom: 12 })
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
