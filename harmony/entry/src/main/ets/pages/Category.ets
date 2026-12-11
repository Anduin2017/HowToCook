import { CATEGORIES, RECIPES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, RouteParam } from '../models/Models';
import { Format } from '../utils/Format';
import { RecipeDataSource } from '../utils/RecipeDataSource';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { CategoryMark, EmptyState } from '../components/Common';
import { RecipeCard } from '../components/RecipeCards';

export interface CategoryParam extends RouteParam {
  key: string;
  title: string;
}

@Component
export struct CategoryPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: CategoryParam = { id: 0, key: 'all', title: '全部菜谱' };
  @StorageProp('darkMode') dark: boolean = false;
  @State activeCategory: string = 'all';
  @State sortMode: number = 0;
  @State columns: number = 2;
  private source: RecipeDataSource = new RecipeDataSource([]);

  aboutToAppear(): void {
    this.activeCategory = this.param.key;
    this.updateData();
  }

  updateData(): void {
    let ids = Format.recipeIdsByCategory(this.activeCategory);
    if (this.sortMode === 1) {
      ids = ids.sort((a: number, b: number) => Format.recipe(a).minutes - Format.recipe(b).minutes);
    } else if (this.sortMode === 2) {
      ids = ids.sort((a: number, b: number) => Format.recipe(a).difficulty - Format.recipe(b).difficulty);
    } else if (this.sortMode === 3) {
      ids = ids.sort((a: number, b: number) => Format.recipe(b).id - Format.recipe(a).id);
    }
    this.source.reset(ids);
  }

  columnsTemplate(): string {
    let result = '1fr';
    for (let i = 1; i < this.columns; i++) {
      result += ' 1fr';
    }
    return result;
  }

  @Builder
  sortChip(label: string, mode: number) {
    Text(label)
      .fontSize(12)
      .fontColor(this.sortMode === mode ? Color.White : AppTheme.secondary(this.dark))
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .backgroundColor(this.sortMode === mode ? AppTheme.primary : AppTheme.surface(this.dark))
      .borderRadius(18)
      .border({ width: 0.6, color: this.sortMode === mode ? AppTheme.primary : AppTheme.line(this.dark) })
      .onClick(() => {
        this.sortMode = mode;
        this.updateData();
      })
  }

  build() {
    Column({ space: 16 }) {
      Row({ space: 12 }) {
        Stack() {
          Circle({ width: 40, height: 40 }).fill(AppTheme.surface(this.dark))
          AppIcon({ name: 'arrowLeft', iconSize: 20, color: AppTheme.text(this.dark) })
        }.onClick(() => this.navStack.pop())
        Column({ space: 2 }) {
          Text(this.activeCategory === 'all' ? '全部菜谱' : Format.category(this.activeCategory).name)
            .fontSize(24).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.text(this.dark))
          Text(`${this.source.totalCount()} 道菜 · 慢慢挑选`)
            .fontSize(11).fontColor(AppTheme.secondary(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      }.width('100%')

      List({ space: 10 }) {
        ListItem() {
          Row({ space: 8 }) {
            Text('全部')
              .fontSize(12)
              .fontColor(this.activeCategory === 'all' ? Color.White : AppTheme.secondary(this.dark))
              .padding({ left: 15, right: 15, top: 9, bottom: 9 })
              .backgroundColor(this.activeCategory === 'all' ? AppTheme.text(this.dark) : AppTheme.surface(this.dark))
              .borderRadius(20)
              .onClick(() => {
                this.activeCategory = 'all';
                this.updateData();
              })
            ForEach(CATEGORIES, (category: CategoryInfo) => {
              Row({ space: 5 }) {
                Circle({ width: 6, height: 6 }).fill(category.color)
                Text(category.name)
                  .fontSize(12)
                  .fontColor(this.activeCategory === category.key ? '#FFFFFF' : AppTheme.secondary(this.dark))
              }
              .alignItems(VerticalAlign.Center)
              .padding({ left: 13, right: 13, top: 9, bottom: 9 })
              .backgroundColor(this.activeCategory === category.key ? AppTheme.primary : AppTheme.surface(this.dark))
              .borderRadius(20)
              .onClick(() => {
                this.activeCategory = category.key;
                this.updateData();
              })
            }, (category: CategoryInfo) => category.key)
          }.padding({ right: 16 })
        }
      }
      .listDirection(Axis.Horizontal).scrollBar(BarState.Off).width('100%').height(38)

      Row({ space: 8 }) {
        this.sortChip('推荐', 0)
        this.sortChip('最快上桌', 1)
        this.sortChip('简单优先', 2)
        Blank()
        Text(this.sortMode === 0 ? '按内容顺序' : '已排序').fontSize(10).fontColor(AppTheme.muted(this.dark))
      }.width('100%')

      if (this.source.totalCount() === 0) {
        EmptyState({ title: '这个分类还没有菜谱', message: '试试其他口味吧。' })
      } else {
        Grid() {
          LazyForEach(this.source, (id: number, index: number) => {
            GridItem() {
              RecipeCard({
                recipeId: id,
                index: index,
                onOpen: (recipeId: number) => AppNavigator.recipe(this.navStack, recipeId)
              })
            }
          }, (id: number) => `${id}-${this.sortMode}`)
        }
        .columnsTemplate(this.columnsTemplate())
        .columnsGap(14)
        .rowsGap(16)
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          const width = Number(newValue.width);
          const next = width >= 1000 ? 4 : width >= 660 ? 3 : 2;
          if (next !== this.columns) {
            this.columns = next;
          }
        })
      }
    }
    .width('100%').height('100%')
    .padding({ left: 20, right: 20, top: 14, bottom: 12 })
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
