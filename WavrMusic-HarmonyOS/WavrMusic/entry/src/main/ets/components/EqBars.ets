import { C } from '../common/Constants';

@Component
export struct EqBars {
  @Prop playing: boolean = false;
  @State private h1: number = 6;
  @State private h2: number = 14;
  @State private h3: number = 10;
  private timer1: number = -1;
  private timer2: number = -1;
  private timer3: number = -1;
  private d1: number = 1;
  private d2: number = -1;
  private d3: number = 1;

  aboutToAppear(): void {
    if (this.playing) this.startAnimation();
  }

  aboutToDisappear(): void {
    this.stopAnimation();
  }

  onDidBuild(): void {
    if (this.playing) this.startAnimation();
    else this.stopAnimation();
  }

  private startAnimation(): void {
    this.timer1 = setInterval(() => {
      this.h1 = Math.min(18, Math.max(4, this.h1 + this.d1 * 2));
      if (this.h1 >= 18 || this.h1 <= 4) this.d1 *= -1;
    }, 150) as number;

    this.timer2 = setInterval(() => {
      this.h2 = Math.min(18, Math.max(4, this.h2 + this.d2 * 2));
      if (this.h2 >= 18 || this.h2 <= 4) this.d2 *= -1;
    }, 200) as number;

    this.timer3 = setInterval(() => {
      this.h3 = Math.min(18, Math.max(4, this.h3 + this.d3 * 2));
      if (this.h3 >= 18 || this.h3 <= 4) this.d3 *= -1;
    }, 180) as number;
  }

  private stopAnimation(): void {
    if (this.timer1 !== -1) { clearInterval(this.timer1); this.timer1 = -1; }
    if (this.timer2 !== -1) { clearInterval(this.timer2); this.timer2 = -1; }
    if (this.timer3 !== -1) { clearInterval(this.timer3); this.timer3 = -1; }
    this.h1 = 6; this.h2 = 14; this.h3 = 10;
  }

  build() {
    Row({ space: 2 }) {
      Column()
        .width(3)
        .height(this.h1)
        .backgroundColor(C.crimson)
        .borderRadius(2)
        .animation({ duration: 150, curve: Curve.EaseInOut })

      Column()
        .width(3)
        .height(this.h2)
        .backgroundColor(C.crimson)
        .borderRadius(2)
        .animation({ duration: 200, curve: Curve.EaseInOut })

      Column()
        .width(3)
        .height(this.h3)
        .backgroundColor(C.crimson)
        .borderRadius(2)
        .animation({ duration: 180, curve: Curve.EaseInOut })
    }
    .height(18)
    .alignItems(VerticalAlign.Bottom)
  }
}
