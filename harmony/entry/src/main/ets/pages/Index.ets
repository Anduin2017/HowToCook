import { RecipeDetailPage, RecipeParam } from './RecipeDetail';
import { CategoryPage, CategoryParam } from './Category';
import { SearchPage } from './Search';
import { FavoritesPage } from './Favorites';
import { KitchenPage } from './Kitchen';
import { ArticleDetailPage, ArticleParam } from './ArticleDetail';
import { TimerPage, TimerParam } from './Timer';
import { HomePage } from './Home';
import { AppIcon } from '../components/AppIcon';
import { AppTheme } from '../utils/Theme';

@Entry
@Component
struct Index {
  @Provide('navStack') navStack: NavPathStack = new NavPathStack();
  @Provide('goSearch') goSearch: () => void = () => this.switchTab(1);
  @Provide('goKitchen') goKitchen: () => void = () => this.switchTab(3);
  @State currentTab: number = 0;
  @State layoutMode: number = 0;
  @StorageProp('darkMode') dark: boolean = false;
  private tabsController: TabsController = new TabsController();

  switchTab(index: number): void {
    this.currentTab = index;
    this.tabsController.changeIndex(index);
  }

  @Builder
  pageMap(name: string, param: Object) {
    NavDestination() {
      if (name === 'recipe') {
        RecipeDetailPage({ param: param as RecipeParam })
      } else if (name === 'category') {
        CategoryPage({ param: param as CategoryParam })
      } else if (name === 'article') {
        ArticleDetailPage({ param: param as ArticleParam })
      } else if (name === 'timer') {
        TimerPage({ param: param as TimerParam })
      }
    }
    .hideTitleBar(true)
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, icon: string, index: number) {
    Column({ space: 4 }) {
      Stack() {
        if (this.currentTab === index) {
          Circle({ width: 42, height: 30 }).fill(AppTheme.primarySoft(this.dark))
        }
        AppIcon({
          name: icon,
          iconSize: 21,
          color: this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark),
          filled: index === 2 && this.currentTab === 2
        })
      }.height(30)
      Text(title)
        .fontSize(10)
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark))
    }
    .width('100%')
    .height(58)
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.switchTab(index))
  }

  @Builder
  sideItem(title: string, icon: string, index: number) {
    Column({ space: 6 }) {
      AppIcon({
        name: icon,
        iconSize: 23,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark),
        filled: index === 2 && this.currentTab === 2
      })
      if (this.layoutMode === 2) {
        Text(title).fontSize(11)
          .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark))
      }
    }
    .width(this.layoutMode === 2 ? 142 : 66)
    .height(this.layoutMode === 2 ? 62 : 56)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentTab === index ? AppTheme.primarySoft(this.dark) : Color.Transparent)
    .borderRadius(18)
    .onClick(() => this.switchTab(index))
  }

  @Builder
  mainTabs() {
    Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
      TabContent() {
        HomePage()
      }.tabBar('')
      TabContent() {
        SearchPage()
      }.tabBar('')
      TabContent() {
        FavoritesPage()
      }.tabBar('')
      TabContent() {
        KitchenPage()
      }.tabBar('')
    }
    .scrollable(false)
    .barHeight(0)
    .animationDuration(240)
    .onChange((index: number) => { this.currentTab = index; })
    .layoutWeight(1)
    .width('100%')
  }

  build() {
    Navigation(this.navStack) {
      GridRow({ columns: 12 }) {
        GridCol({ span: { xs: 12, sm: 12, md: 12, lg: 12 } }) {
          Row() {
            if (this.layoutMode === 2) {
              Column({ space: 10 }) {
                Row({ space: 10 }) {
                  Stack() {
                    Circle({ width: 38, height: 38 }).fill(AppTheme.primary)
                    AppIcon({ name: 'pot', iconSize: 21, color: '#FFFFFF' })
                  }
                  Column({ space: 2 }) {
                    Text('今天做点好的').fontSize(15).fontFamily('Cook Serif')
                      .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
                    Text('HOW TO COOK').fontSize(8).letterSpacing(1.5).fontColor(AppTheme.muted(this.dark))
                  }.alignItems(HorizontalAlign.Start)
                }.width('100%').padding({ left: 12, bottom: 24, top: 18 })

                this.sideItem('首页', 'home', 0)
                this.sideItem('搜索', 'search', 1)
                this.sideItem('收藏', 'heart', 2)
                this.sideItem('厨房', 'timer', 3)
                Blank()
                Text(this.dark ? '暗色模式' : '亮色模式')
                  .fontSize(10).fontColor(AppTheme.muted(this.dark)).padding({ bottom: 20 })
              }
              .width(174).height('100%').alignItems(HorizontalAlign.Center)
              .backgroundColor(AppTheme.surface(this.dark))
            } else {
              Column({ space: 12 }) {
                Stack() {
                  Circle({ width: 42, height: 42 }).fill(AppTheme.primary)
                  AppIcon({ name: 'pot', iconSize: 23, color: '#FFFFFF' })
                }.margin({ top: 22, bottom: 20 })
                this.sideItem('首页', 'home', 0)
                this.sideItem('搜索', 'search', 1)
                this.sideItem('收藏', 'heart', 2)
                this.sideItem('厨房', 'timer', 3)
                Blank()
              }
              .width(88).height('100%').alignItems(HorizontalAlign.Center)
              .backgroundColor(AppTheme.surface(this.dark))
            }

            Column() {
              this.mainTabs()
              if (this.layoutMode === 0) {
                Row() {
                  this.tabItem('首页', 'home', 0)
                  this.tabItem('搜索', 'search', 1)
                  this.tabItem('收藏', 'heart', 2)
                  this.tabItem('厨房', 'timer', 3)
                }
                .width('100%')
                .height(66)
                .padding({ left: 12, right: 12, bottom: 6 })
                .backgroundColor(AppTheme.surface(this.dark))
                .border({ width: { top: 0.6 }, color: AppTheme.line(this.dark) })
              }
            }
            .layoutWeight(1)
            .height('100%')
          }
          .width('100%')
          .height('100%')
        }
      }
      .width('100%').height('100%')
      .onAreaChange((oldValue: Area, newValue: Area) => {
        const width = Number(newValue.width);
        this.layoutMode = width >= 1000 ? 2 : width >= 600 ? 1 : 0;
      })
    }
    .navDestination(this.pageMap)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .hideToolBar(true)
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
