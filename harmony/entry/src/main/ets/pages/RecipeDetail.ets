import { ContentBlock, Recipe, RecipeImage, RouteParam } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { Pill } from '../components/Common';
import { FavoriteButton } from '../components/RecipeCards';
import { BlockImageView, ContentBlockView } from '../components/ContentBlocks';

export interface RecipeParam extends RouteParam {
  id: number;
}

@Component
export struct RecipeDetailPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: RecipeParam = { id: 0 };
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('completedSteps') completed: string[] = [];
  @State tab: number = 0;

  @State showCookingMode: boolean = false;
  @State cookStepIndex: number = 0;
  @State imageFailed: boolean = false;

  get recipe(): Recipe {
    return Format.recipe(this.param.id);
  }

  get steps(): ContentBlock[] {
    return this.recipe.blocks.filter((block: ContentBlock) => block.kind === 'step');
  }

  get doneCount(): number {
    return this.steps.filter((block: ContentBlock) => AppStore.isStepDone(this.completed, this.recipe.id, block.id)).length;
  }

  get progress(): number {
    return this.steps.length === 0 ? 0 : this.doneCount / this.steps.length;
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  openArticle(id: number): void {
    AppNavigator.article(this.navStack, id);
  }

  openTimer(minutes: number, label: string): void {
    AppNavigator.timer(this.navStack, this.recipe.id, minutes, label);
  }

  @Builder
  topBar() {
    Row({ space: 10 }) {
      Stack() {
        Circle({ width: 40, height: 40 }).fill('#B3211F1A')
        AppIcon({ name: 'arrowLeft', iconSize: 20, color: '#FFFFFF' })
      }.onClick(() => this.navStack.pop())
      Blank()
      Pill({ text: Format.category(this.recipe.category).name, color: '#FFFFFF', filled: true, small: true })
        .backgroundColor('#80211F1A')
      FavoriteButton({ recipeId: this.recipe.id, light: true, iconSize: 20 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 8 })
    .position({ x: 0, y: 0 })
    .zIndex(5)
  }

  @Builder
  recipeHeader() {
    Stack({ alignContent: Alignment.BottomStart }) {
      if (this.recipe.coverFull && !this.imageFailed) {
        Image($rawfile(`images/${this.recipe.coverFull}`))
          .width('100%').height('100%').objectFit(ImageFit.Cover)
          .onError(() => { this.imageFailed = true; })
      } else {
        Column()
          .width('100%').height('100%')
          .linearGradient({ angle: 135, colors: [[Format.category(this.recipe.category).color, 0], ['#292D27', 1]] })
        Text(Format.category(this.recipe.category).mark)
          .fontSize(150).fontFamily('Cook Serif').fontColor('#1AFFFFFF')
          .position({ right: 18, top: 50 })
      }
      Column().width('100%').height('100%')
        .linearGradient({ angle: 180, colors: [['#4D171812', 0], ['#00000000', 0.3], ['#D9171812', 1]] })
      Column({ space: 10 }) {
        Text(this.recipe.name)
          .fontSize(36).lineHeight(44).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(Color.White).maxLines(2)
        Row({ space: 15 }) {
          if (this.recipe.minutes > 0) {
            Row({ space: 5 }) {
              AppIcon({ name: 'clock', iconSize: 14, color: '#D9FFFFFF' })
              Text(this.recipe.duration).fontSize(12).fontColor('#D9FFFFFF')
            }
          }
          Row({ space: 5 }) {
            AppIcon({ name: 'flame', iconSize: 14, color: '#D9FFFFFF' })
            Text(`难度 ${this.recipe.difficulty}/5`).fontSize(12).fontColor('#D9FFFFFF')
          }
          Row({ space: 5 }) {
            AppIcon({ name: 'users', iconSize: 14, color: '#D9FFFFFF' })
            Text(this.recipe.servings).fontSize(12).fontColor('#D9FFFFFF').maxLines(1)
          }
          if (this.recipe.calories > 0) {
            Row({ space: 5 }) {
              AppIcon({ name: 'flame', iconSize: 14, color: '#D9FFFFFF' })
              Text(`${this.recipe.calories} 千卡`).fontSize(12).fontColor('#D9FFFFFF').maxLines(1)
            }
          }
        }.width('100%')
      }
      .width('100%').alignItems(HorizontalAlign.Start).padding(22)
    }
    .width('100%').height(390)
  }

  @Builder
  stickyTabs() {
    Row({ space: 26 }) {
      this.tabItem('准备食材', 0)
      this.tabItem(`制作步骤 ${this.doneCount}/${this.steps.length}`, 1)
      this.tabItem('小贴士', 2)
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .padding({ left: 22, right: 22, top: 8 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 9 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
        .maxLines(1)
      Stack() {
        Divider().strokeWidth(3).color(this.tab === index ? AppTheme.primary : Color.Transparent)
      }.width(28).height(3)
    }.onClick(() => {
      animateTo({ duration: 220, curve: Curve.EaseInOut }, () => { this.tab = index; });
    })
  }

  @Builder
  ingredientPanel() {
    Column({ space: 18 }) {
      if (this.recipe.summary.length > 0) {
        Text(this.recipe.summary)
          .fontSize(14).lineHeight(25).fontColor(AppTheme.secondary(this.dark))
          .width('100%')
      }

      if (this.recipe.gallery.length > 1) {
        Column({ space: 10 }) {
          Text('成品与步骤预览').fontSize(17).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
          List({ space: 10 }) {
            ForEach(this.recipe.gallery.slice(1), (image: RecipeImage) => {
              ListItem() {
                Column() {
                  BlockImageView({ image: image, compact: true }).width(220)
                }
              }
            }, (image: RecipeImage) => image.src)
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(142)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }

      Row({ space: 12 }) {
        AppIcon({ name: 'users', iconSize: 20, color: AppTheme.primary })
        Column({ space: 3 }) {
          Text(`配方份量：${this.recipe.servings}`).fontSize(13).fontWeight(FontWeight.Medium)
            .fontColor(AppTheme.text(this.dark))
          Text('具体人数与用量以原文“计算”章节为准').fontSize(10).fontColor(AppTheme.muted(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      }
      .width('100%').padding(15)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)

      Column({ space: 4 }) {
        Row() {
          Text('必备原料和工具').fontSize(19).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).layoutWeight(1)
          Text(`${this.recipe.ingredients.length} 项`).fontSize(11).fontColor(AppTheme.muted(this.dark))
        }.width('100%').margin({ bottom: 7 })
        ForEach(this.recipe.ingredients, (ingredient: string, index: number) => {
          Row({ space: 11 }) {
            Text(String(index + 1).padStart(2, '0'))
              .fontSize(10).fontColor(AppTheme.muted(this.dark)).width(22)
            Text(ingredient)
              .fontSize(14).lineHeight(22).fontColor(AppTheme.text(this.dark)).layoutWeight(1)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
          .border({ width: { bottom: 0.5 }, color: AppTheme.line(this.dark) })
        }, (ingredient: string, index: number) => `${index}-${ingredient}`)
      }.width('100%').alignItems(HorizontalAlign.Start)

      if (this.recipe.calculation.length > 0) {
        Column({ space: 4 }) {
          Text('用量与计算').fontSize(19).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).margin({ bottom: 8 })
          ForEach(this.recipe.calculation, (block: ContentBlock) => {
            ContentBlockView({
              block: block, recipeId: this.recipe.id, showStepActions: false,
              onRecipe: (id: number) => this.openRecipe(id),
              onArticle: (id: number) => this.openArticle(id)
            })
          }, (block: ContentBlock) => block.id)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }

      this.sourceAndLicense()
      this.startCookingButton()
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 18, bottom: 36 })
  }

  @Builder
  stepsPanel() {
    Column({ space: 8 }) {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(this.doneCount === this.steps.length ? '所有步骤都完成了，开饭吧。' : `已完成 ${this.doneCount} / ${this.steps.length} 步`)
            .fontSize(13).fontColor(AppTheme.text(this.dark)).fontWeight(FontWeight.Medium)
          Progress({ value: this.progress * 100, total: 100, type: ProgressType.Linear })
            .width('100%').height(5).color(AppTheme.sage).backgroundColor(AppTheme.soft(this.dark))
            .borderRadius(3)
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        if (this.doneCount > 0) {
          Text('重置').fontSize(11).fontColor(AppTheme.muted(this.dark))
            .onClick(() => this.resetSteps())
        }
      }
      .width('100%').padding(15).backgroundColor(AppTheme.surface(this.dark)).borderRadius(16)
      .margin({ bottom: 10 })

      ForEach(this.recipe.blocks, (block: ContentBlock) => {
        ContentBlockView({
          block: block,
          recipeId: this.recipe.id,
          showStepActions: true,
          onRecipe: (id: number) => this.openRecipe(id),
          onArticle: (id: number) => this.openArticle(id),
          onTimer: (minutes: number, label: string) => this.openTimer(minutes, label)
        })
      }, (block: ContentBlock) => block.id)

      if (this.steps.length > 0 && this.doneCount === this.steps.length) {
        Column({ space: 10 }) {
          AppIcon({ name: 'check', iconSize: 30, color: AppTheme.sage })
          Text('这道菜完成啦').fontSize(20).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
          Text('记录本次成果，下次可以在「做过」里找到。').fontSize(12).fontColor(AppTheme.secondary(this.dark))
          Button('完成这道菜', { type: ButtonType.Capsule })
            .height(42).backgroundColor(AppTheme.sage).fontSize(14)
            .onClick(() => {
              AppStore.markCooked(this.recipe.id);
              this.navStack.pop();
            })
        }
        .width('100%').padding(26).margin({ top: 18 })
        .backgroundColor(this.dark ? '#26332E' : '#E7EEE8').borderRadius(20)
      }
      this.sourceAndLicense()
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 18, bottom: 36 })
  }

  @Builder
  notesPanel() {
    Column({ space: 6 }) {
      if (this.recipe.notes.length === 0) {
        Text('这道菜没有额外提示，按步骤操作即可。')
          .fontSize(14).lineHeight(24).fontColor(AppTheme.secondary(this.dark))
      }
      ForEach(this.recipe.notes, (block: ContentBlock) => {
        ContentBlockView({
          block: block, recipeId: this.recipe.id, showStepActions: false,
          onRecipe: (id: number) => this.openRecipe(id),
          onArticle: (id: number) => this.openArticle(id)
        })
      }, (block: ContentBlock) => block.id)
      this.sourceAndLicense()
      this.startCookingButton()
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 18, bottom: 36 })
  }

  @Builder
  sourceAndLicense() {
    Column({ space: 8 }) {
      Divider().color(AppTheme.line(this.dark))
      Row({ space: 7 }) {
        AppIcon({ name: 'book', iconSize: 14, color: AppTheme.muted(this.dark) })
        Text('原文：HowToCook 开源社区').fontSize(11).fontColor(AppTheme.muted(this.dark)).layoutWeight(1)
        Row({ space: 3 }) {
          Text('查看原文').fontSize(11).fontColor(AppTheme.secondary(this.dark))
          AppIcon({ name: 'external', iconSize: 12, color: AppTheme.secondary(this.dark) })
        }.onClick(() => AppStore.openExternal(Format.sourceUrl(this.recipe.sourcePath)))
      }.width('100%')
      Text('菜谱内容遵循 Unlicense；操作时请注意用火、刀具、生食与食品安全。')
        .fontSize(10).lineHeight(17).fontColor(AppTheme.muted(this.dark))
    }.width('100%').margin({ top: 24 })
  }

  @Builder
  startCookingButton() {
    Row({ space: 9 }) {
      AppIcon({ name: 'pot', iconSize: 20, color: '#FFFFFF' })
      Text(this.doneCount > 0 ? `继续做菜 · ${this.doneCount}/${this.steps.length}` : '开始逐步做菜')
        .fontSize(15).fontWeight(FontWeight.Medium).fontColor(Color.White)
    }
    .justifyContent(FlexAlign.Center)
    .width('100%').height(52)
    .backgroundColor(AppTheme.primary)
    .borderRadius(18)
    .margin({ top: 22 })
    .onClick(() => {
      const firstUndone = this.steps.findIndex((block: ContentBlock) => !AppStore.isStepDone(this.completed, this.recipe.id, block.id));
      this.cookStepIndex = Math.max(0, firstUndone);
      this.showCookingMode = true;
    })
  }

  @Builder
  cookingMode() {
    Column() {
      Row() {
        Text('专注做菜').fontSize(13).letterSpacing(1.5).fontColor('#99FFFFFF').layoutWeight(1)
        Stack() {
          Circle({ width: 38, height: 38 }).fill('#14FFFFFF')
          AppIcon({ name: 'close', iconSize: 20, color: '#FFFFFF' })
        }.onClick(() => { this.showCookingMode = false; })
      }.width('100%').padding({ left: 22, right: 22, top: 20 })

      if (this.steps.length > 0) {
        Text(`${this.cookStepIndex + 1} / ${this.steps.length}`)
          .fontSize(13).fontColor('#E7B39B').width('100%').padding({ left: 26, top: 30 })
        Scroll() {
          Column({ space: 20 }) {
            Text(this.steps[this.cookStepIndex].text)
              .fontSize(25).lineHeight(40).fontFamily('Cook Serif').fontColor(Color.White)
              .width('100%')
            ForEach(this.steps[this.cookStepIndex].images, (image: RecipeImage) => {
              Image($rawfile(`images/${image.src}`)).width('100%').aspectRatio(1.35)
                .objectFit(ImageFit.Cover).borderRadius(20)
            }, (image: RecipeImage) => image.src)
            Row({ space: 8 }) {
              ForEach(Format.extractMinutes(this.steps[this.cookStepIndex].text), (minutes: number) => {
                Text(`计时 ${minutes} 分钟`)
                  .fontSize(13).fontColor('#F3C7B2').padding({ left: 14, right: 14, top: 9, bottom: 9 })
                  .backgroundColor('#12FFFFFF').borderRadius(18)
                  .onClick(() => this.openTimer(minutes, this.steps[this.cookStepIndex].text))
              }, (minutes: number) => `focus-timer-${minutes}`)
            }
          }.width('100%').padding({ left: 26, right: 26, top: 16, bottom: 30 })
        }.layoutWeight(1).scrollBar(BarState.Off)

        Row({ space: 12 }) {
          Button('上一步')
            .layoutWeight(1).height(50).fontSize(15)
            .backgroundColor('#12FFFFFF').fontColor(Color.White)
            .enabled(this.cookStepIndex > 0)
            .onClick(() => {
              if (this.cookStepIndex > 0) {
                this.cookStepIndex -= 1;
              }
            })
          Button(this.cookStepIndex === this.steps.length - 1 ? '完成本步' : '完成并继续')
            .layoutWeight(1.6).height(50).fontSize(15)
            .backgroundColor(AppTheme.primary).fontColor(Color.White)
            .onClick(() => {
              const block = this.steps[this.cookStepIndex];
              if (!AppStore.isStepDone(this.completed, this.recipe.id, block.id)) {
                AppStore.toggleStep(this.recipe.id, block.id);
              }
              if (this.cookStepIndex < this.steps.length - 1) {
                this.cookStepIndex += 1;
              } else {
                this.showCookingMode = false;
                this.tab = 1;
              }
            })
        }.width('100%').padding({ left: 22, right: 22, bottom: 30 })
      }
    }
    .width('100%').height('100%').backgroundColor('#191C18')
  }

  build() {
    Stack() {
      Column() {
        this.topBar()
        Scroll() {
          Column() {
            this.recipeHeader()
            this.stickyTabs()
            if (this.tab === 0) {
              this.ingredientPanel()
            } else if (this.tab === 1) {
              this.stepsPanel()
            } else {
              this.notesPanel()
            }
          }.width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }.width('100%').height('100%')

      if (this.showCookingMode) {
        this.cookingMode()
      }
    }
    .width('100%').height('100%')
    .backgroundColor(AppTheme.bg(this.dark))
  }

  resetSteps(): void {
    AppStore.clearRecipeSteps(this.recipe.id);
  }
}
