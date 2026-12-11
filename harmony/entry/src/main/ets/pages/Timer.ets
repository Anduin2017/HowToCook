import { RouteParam } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from '../components/AppIcon';
import { promptAction } from '@kit.ArkUI';
import { vibrator } from '@kit.SensorServiceKit';

export interface TimerParam extends RouteParam {
  minutes: number;
  label: string;
}

@Component
export struct TimerPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: TimerParam = { id: 0, minutes: 10, label: '' };
  @StorageProp('darkMode') dark: boolean = false;
  @State totalSeconds: number = 600;
  @State remainingSeconds: number = 600;
  @State running: boolean = false;
  @State finished: boolean = false;
  private endAt: number = 0;
  private timerId: number = -1;

  aboutToAppear(): void {
    const minutes = this.param.minutes > 0 ? this.param.minutes : 10;
    this.totalSeconds = Math.round(minutes * 60);
    this.remainingSeconds = this.totalSeconds;
  }

  aboutToDisappear(): void {
    this.stopTicking();
  }

  startTicking(): void {
    this.stopTicking();
    this.tick();
    this.timerId = setInterval(() => this.tick(), 250);
  }

  stopTicking(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  tick(): void {
    if (!this.running) {
      return;
    }
    const remaining = Math.max(0, Math.ceil((this.endAt - Date.now()) / 1000));
    this.remainingSeconds = remaining;
    if (remaining <= 0) {
      this.running = false;
      this.finished = true;
      this.stopTicking();
      this.notifyFinished();
    }
  }

  notifyFinished(): void {
    promptAction.showDialog({
      title: '时间到',
      message: '烹饪计时已结束，请及时检查火候与食物状态。',
      buttons: [{ text: '知道了', color: AppTheme.primary }]
    }).catch(() => {});
    try {
      vibrator.startVibration({ type: 'time', duration: 800 }, { id: 0, usage: 'notification' }).catch(() => {});
    } catch (error) {
      // Vibration is optional on devices without a motor or permission.
    }
  }

  toggle(): void {
    if (this.finished) {
      this.reset();
      return;
    }
    if (this.running) {
      this.running = false;
      this.stopTicking();
    } else {
      this.endAt = Date.now() + this.remainingSeconds * 1000;
      this.running = true;
      this.startTicking();
    }
  }

  reset(): void {
    this.running = false;
    this.finished = false;
    this.endAt = 0;
    this.remainingSeconds = this.totalSeconds;
    this.stopTicking();
  }

  adjust(minutes: number): void {
    if (this.running) {
      return;
    }
    this.totalSeconds = Math.max(60, Math.min(240 * 60, this.totalSeconds + minutes * 60));
    this.remainingSeconds = this.totalSeconds;
    this.finished = false;
  }

  timeText(): string {
    const hours = Math.floor(this.remainingSeconds / 3600);
    const minutes = Math.floor((this.remainingSeconds % 3600) / 60);
    const seconds = this.remainingSeconds % 60;
    const mm = String(minutes).padStart(2, '0');
    const ss = String(seconds).padStart(2, '0');
    return hours > 0 ? `${String(hours).padStart(2, '0')}:${mm}:${ss}` : `${mm}:${ss}`;
  }

  build() {
    Column({ space: 20 }) {
      Row() {
        Stack() {
          Circle({ width: 40, height: 40 }).fill(AppTheme.surface(this.dark))
          AppIcon({ name: 'arrowLeft', iconSize: 20, color: AppTheme.text(this.dark) })
        }.onClick(() => this.navStack.pop())
        Text('厨房计时器').fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark)).margin({ left: 12 }).layoutWeight(1)
        if (this.remainingSeconds !== this.totalSeconds || this.running) {
          AppIcon({ name: 'reset', iconSize: 20, color: AppTheme.secondary(this.dark) })
            .onClick(() => this.reset())
        }
      }.width('100%')

      Blank()

      Stack() {
        Circle({ width: 280, height: 280 })
          .fill(AppTheme.surface(this.dark))
          .stroke(AppTheme.line(this.dark)).strokeWidth(10)
        Circle({ width: 242, height: 242 })
          .fill(this.finished ? AppTheme.primarySoft(this.dark) : AppTheme.bg(this.dark))
        Column({ space: 12 }) {
          AppIcon({ name: this.finished ? 'check' : 'timer', iconSize: 30, color: this.finished ? AppTheme.sage : AppTheme.primary })
          Text(this.finished ? '时间到' : this.timeText())
            .fontSize(this.timeText().length > 5 ? 48 : 62)
            .fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
            .fontColor(this.finished ? AppTheme.sage : AppTheme.text(this.dark))
          Text(this.running ? '正在计时' : this.remainingSeconds === this.totalSeconds ? '准备开始' : '已暂停')
            .fontSize(12).letterSpacing(1.5).fontColor(AppTheme.secondary(this.dark))
        }
      }
      .width(300).height(300)
      .scale({ x: this.running ? 1.015 : 1, y: this.running ? 1.015 : 1 })
      .animation({ duration: 900, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })

      if (this.param.label.length > 0) {
        Text(this.param.label)
          .fontSize(13).lineHeight(21).textAlign(TextAlign.Center)
          .fontColor(AppTheme.secondary(this.dark)).maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis }).constraintSize({ maxWidth: 320 })
      }

      Row({ space: 12 }) {
        Button('− 1 分钟')
          .height(44).layoutWeight(1).fontSize(13)
          .backgroundColor(AppTheme.surface(this.dark)).fontColor(AppTheme.text(this.dark))
          .enabled(!this.running && this.totalSeconds > 60)
          .onClick(() => this.adjust(-1))
        Button('+ 1 分钟')
          .height(44).layoutWeight(1).fontSize(13)
          .backgroundColor(AppTheme.surface(this.dark)).fontColor(AppTheme.text(this.dark))
          .enabled(!this.running)
          .onClick(() => this.adjust(1))
      }.width('100%').constraintSize({ maxWidth: 360 })

      Button(this.finished ? '再计一次' : this.running ? '暂停' : this.remainingSeconds < this.totalSeconds ? '继续' : '开始计时')
        .width('100%').constraintSize({ maxWidth: 360 }).height(56).fontSize(17).fontWeight(FontWeight.Medium)
        .backgroundColor(this.finished ? AppTheme.sage : AppTheme.primary)
        .borderRadius(18)
        .onClick(() => this.toggle())

      Text('计时依据系统时间校准；切回应用后会自动更新。请同时留意食物实际状态。')
        .fontSize(10).textAlign(TextAlign.Center).lineHeight(17)
        .fontColor(AppTheme.muted(this.dark)).constraintSize({ maxWidth: 320 })

      Blank()
    }
    .width('100%').height('100%')
    .constraintSize({ maxWidth: 620 })
    .padding({ left: 22, right: 22, top: 14, bottom: 24 })
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
