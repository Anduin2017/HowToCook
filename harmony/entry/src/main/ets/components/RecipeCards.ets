import { Recipe } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from './AppIcon';
import { CategoryMark, Pill } from './Common';

@Component
export struct FavoriteButton {
  @Prop recipeId: number = 0;
  @Prop light: boolean = false;
  @Prop iconSize: number = 20;
  @StorageProp('favorites') favorites: number[] = [];
  @State pop: boolean = false;

  build() {
    Stack() {
      Circle({ width: 38, height: 38 })
        .fill(this.light ? '#6624211D' : (this.isFavorite() ? AppTheme.primarySoft(false) : '#E8FFFDF8'))
      AppIcon({
        name: 'heart',
        iconSize: this.iconSize,
        color: this.isFavorite() ? AppTheme.primary : (this.light ? '#FFFFFF' : '#4B5047'),
        filled: this.isFavorite()
      })
      .scale({ x: this.pop ? 1.28 : 1, y: this.pop ? 1.28 : 1 })
      .animation({ duration: 220, curve: Curve.EaseOut })
    }
    .width(42)
    .height(42)
    .onClick(() => {
      animateTo({ duration: 160, curve: Curve.EaseOut }, () => {
        this.pop = true;
      });
      AppStore.toggleFavorite(this.recipeId);
      setTimeout(() => {
        animateTo({ duration: 260, curve: Curve.Friction }, () => {
          this.pop = false;
        });
      }, 130);
    })
    .accessibilityText(this.isFavorite() ? '取消收藏' : '收藏菜谱')
  }

  private isFavorite(): boolean {
    return this.favorites.includes(this.recipeId);
  }
}

@Component
export struct RecipeCard {
  @Prop recipeId: number = 0;
  @Prop index: number = 0;
  @State pressed: boolean = false;
  @State entered: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  get recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Column({ space: 11 }) {
      Stack({ alignContent: Alignment.TopStart }) {
        if (this.recipe.cover.length > 0 && !this.imageFailed) {
          Image($rawfile(`images/${this.recipe.cover}`))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .borderRadius({ topLeft: 20, topRight: 20 })
            .onError(() => {
              this.imageFailed = true;
            })
        } else {
          CategoryMark({ category: Format.category(this.recipe.category), markSize: 52, radius: 0 })
        }

        Row() {
          Pill({ text: Format.category(this.recipe.category).name, color: '#FFFFFF', filled: true, small: true })
            .backgroundColor('#6626261F')
          Blank()
          FavoriteButton({ recipeId: this.recipeId, light: this.recipe.cover.length > 0, iconSize: 18 })
        }
        .width('100%')
        .padding({ left: 10, right: 8, top: 8 })
      }
      .width('100%')
      .aspectRatio(1.28)
      .clip(true)
      .borderRadius({ topLeft: 20, topRight: 20 })
      .backgroundColor(AppTheme.soft(this.dark))

      Column({ space: 7 }) {
        Text(this.recipe.name)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Row({ space: 11 }) {
          if (this.recipe.minutes > 0) {
            Row({ space: 4 }) {
              AppIcon({ name: 'clock', iconSize: 12, color: AppTheme.muted(this.dark) })
              Text(this.recipe.duration).fontSize(11).fontColor(AppTheme.secondary(this.dark)).maxLines(1)
            }
          }
          Row({ space: 3 }) {
            AppIcon({ name: 'flame', iconSize: 12, color: AppTheme.muted(this.dark) })
            Text(this.recipe.difficulty + ''.replace('★', '') || '家常').fontSize(10).fontColor(AppTheme.secondary(this.dark)).maxLines(1)
          }
          Blank()
        }
        .width('100%')
      }
      .padding({ left: 14, right: 14, bottom: 14 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(20)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .clip(true)
    .scale({ x: this.pressed ? 0.975 : 1, y: this.pressed ? 0.975 : 1 })
    .opacity(this.entered ? 1 : 0)
    .translate({ y: this.entered ? 0 : 16 })
    .animation({ duration: 360, delay: Math.min(this.index % 8, 7) * 45, curve: Curve.EaseOut })
    .onAppear(() => {
      this.entered = true;
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 140 }, () => { this.pressed = true; });
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        animateTo({ duration: 180, curve: Curve.EaseOut }, () => { this.pressed = false; });
      }
    })
    .onClick(() => this.onOpen(this.recipeId))
    .accessibilityText(`${this.recipe.name}，${Format.category(this.recipe.category).name}`)
  }
}

@Component
export struct RecipeRow {
  @Prop recipeId: number = 0;
  @Prop showCategory: boolean = true;
  @State pressed: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  get recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Row({ space: 14 }) {
      Stack() {
        if (this.recipe.cover && !this.imageFailed) {
          Image($rawfile(`images/${this.recipe.cover}`))
            .width('100%').height('100%').objectFit(ImageFit.Cover)
            .onError(() => { this.imageFailed = true; })
        } else {
          CategoryMark({ category: Format.category(this.recipe.category), markSize: 36, radius: 15 })
        }
      }
      .width(104)
      .height(104)
      .borderRadius(16)
      .clip(true)
      .backgroundColor(AppTheme.soft(this.dark))

      Column({ space: 7 }) {
        Row() {
          Text(this.recipe.name)
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppTheme.text(this.dark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          FavoriteButton({ recipeId: this.recipeId, iconSize: 17 })
        }
        .width('100%')

        Text(this.recipe.summary || this.recipe.title)
          .fontSize(12)
          .lineHeight(18)
          .fontColor(AppTheme.secondary(this.dark))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        Row({ space: 9 }) {
          if (this.showCategory) {
            Text(Format.category(this.recipe.category).name)
              .fontSize(10)
              .fontColor(Format.category(this.recipe.category).color)
          }
          if (this.recipe.minutes > 0) {
            Text(this.recipe.duration).fontSize(10).fontColor(AppTheme.muted(this.dark)).maxLines(1)
          }
          Text(`${this.recipe.difficulty} 难度`).fontSize(10).fontColor(AppTheme.muted(this.dark)).maxLines(1)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .height(104)
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 2, bottom: 2, right: 10 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(20)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .scale({ x: this.pressed ? 0.985 : 1, y: this.pressed ? 0.985 : 1 })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 120 }, () => { this.pressed = true; });
      } else {
        animateTo({ duration: 180 }, () => { this.pressed = false; });
      }
    })
    .onClick(() => this.onOpen(this.recipeId))
  }
}

@Component
export struct HeroRecipeCard {
  @Prop recipeId: number = 0;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  get recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Stack({ alignContent: Alignment.BottomStart }) {
      if (this.recipe.cover && !this.imageFailed) {
        Image($rawfile(`images/${this.recipe.coverFull || this.recipe.cover}`))
          .width('100%').height('100%').objectFit(ImageFit.Cover)
          .onError(() => { this.imageFailed = true; })
      } else {
        CategoryMark({ category: Format.category(this.recipe.category), markSize: 92, radius: 26 })
      }
      Column()
        .width('100%').height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#00000000', 0.25], ['#22171812', 0.48], ['#E6171812', 1.0]]
        })

      Column({ space: 9 }) {
        Row({ space: 8 }) {
          Text('今日灵感')
            .fontSize(10).letterSpacing(1.5).fontColor('#F6E8D6')
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#1FFFFFFF').borderRadius(20)
          Text(Format.category(this.recipe.category).name)
            .fontSize(10).fontColor('#B3FFFFFF')
        }
        Text(this.recipe.name)
          .fontSize(32)
          .fontFamily('Cook Serif')
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 14 }) {
          if (this.recipe.minutes > 0) {
            Row({ space: 5 }) {
              AppIcon({ name: 'clock', iconSize: 14, color: '#CCFFFFFF' })
              Text(this.recipe.duration).fontSize(12).fontColor('#CCFFFFFF')
            }
          }
          Row({ space: 5 }) {
            AppIcon({ name: 'flame', iconSize: 14, color: '#CCFFFFFF' })
            Text(`难度 ${this.recipe.difficulty}/5`).fontSize(12).fontColor('#CCFFFFFF')
          }
          Blank()
          Row({ space: 5 }) {
            Text('开始做').fontSize(12).fontColor(Color.White)
            AppIcon({ name: 'arrowRight', iconSize: 15, color: '#FFFFFF' })
          }
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(22)

      Row() {
        Blank()
        FavoriteButton({ recipeId: this.recipeId, light: true, iconSize: 20 })
      }
      .width('100%')
      .padding({ top: 12, right: 12 })
      .position({ x: 0, y: 0 })
    }
    .width('100%')
    .height(350)
    .borderRadius(26)
    .clip(true)
    .onClick(() => this.onOpen(this.recipeId))
  }
}
