import Constants from '../common/constants/Constants';
import { ArcButton, ArcButtonOptions, ArcButtonPosition, ArcButtonStyleMode, ColorMetrics } from '@kit.ArkUI';

@Entry
@Component
struct VerificationWindowPage {
  @State isInputWrong: boolean = false;
  @State inputText: string = '';
  @State isPressed: boolean = false;
  @State boxValues: string[] = ['', '', '', ''];
  @State isLoading: boolean = false;
  private clearInputTimeout: number | undefined;

  build() {
    Scroll() {
      Column() {

        Text('Please enter the code')
          .width('90%')
          .textAlign(TextAlign.Center)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .padding({ top: 50, bottom: 5 })

        Row({ space: 8 }) {
          Box({ value: this.boxValues[0], isActive: this.inputText.length === 0, isError: this.isInputWrong }).margin(5)
          Box({ value: this.boxValues[1], isActive: this.inputText.length === 1, isError: this.isInputWrong }).margin(5)
          Box({ value: this.boxValues[2], isActive: this.inputText.length === 2, isError: this.isInputWrong }).margin(5)
          Box({ value: this.boxValues[3], isActive: this.inputText.length === 3, isError: this.isInputWrong }).margin(5)
        }
        .width('90%')
        .justifyContent(FlexAlign.SpaceAround)
        .onClick(() => {
          focusControl.requestFocus('otpInput');
        })

        TextInput({ text: this.inputText })
          .onChange((value: string) => {
            if (this.isInputWrong) {
              this.isInputWrong = false;
            }
            if (this.clearInputTimeout) {
              clearTimeout(this.clearInputTimeout);
              this.clearInputTimeout = undefined;
            }
            if (value.length <= 4) {
              this.inputText = value;
              this.updateBoxValues(value);
            }
          })
          .enablePreviewText(false)
          .maxLength(4)
          .id('otpInput')
          .type(InputType.Number)
          .fontColor(Color.Transparent)
          .backgroundColor(Color.Transparent)
          .width(0)
          .height(0)
          .opacity(0)
          .defaultFocus(true)
          .focusOnTouch(true)
          .caretColor(Color.Transparent)

        if ((this.inputText.length !== 4 && this.isPressed) || this.isInputWrong) {
          Row({ space: 5 }) {
            Image($r('app.media.error'))
              .width(16)
              .height(16)
              .padding(2)
              .fillColor(Color.Red)

            Text(this.inputText.length !== 4 ? 'Please fill the area' : 'Incorrect PIN')
              .fontSize(12)
              .fontColor(Color.Red)
              .fontWeight(FontWeight.Medium)
          }
          .margin({ top: 10 })
        }

        ArcButton({
          options: new ArcButtonOptions({
            label: this.isLoading ? 'Verifying...' : 'Verify',
            position: ArcButtonPosition.BOTTOM_EDGE,
            styleMode: ArcButtonStyleMode.CUSTOM,
            backgroundColor: ColorMetrics.resourceColor($r('app.color.button')),
            onClick: () => {
              if (this.isLoading) return;
              this.isPressed = true
              if (this.inputText.length === 4) {
                this.isLoading = true;
                setTimeout(() => {
                  this.isLoading = false;
                  // Mock validation check (e.g., successful unlock)
                  if (this.inputText === '1234') {
                    this.isInputWrong = false;
                  } else {
                    this.isInputWrong = true;
                    // Auto-clear on failure after a brief delay so user can try again
                    this.clearInputTimeout = setTimeout(() => {
                      this.inputText = '';
                      this.updateBoxValues('');
                      this.clearInputTimeout = undefined;
                    }, 1500);
                  }
                }, 1000);
              } else {
                this.isInputWrong = true;
              }
            }
          })
        })
          .margin({ top: 30 })

      }
      .backgroundColor(Color.White)
      .alignItems(HorizontalAlign.Center)
      .borderRadius($r('app.float.verify_ok_margin'))
    }
    .height(Constants.FULL_PARENT)
    .width(Constants.FULL_PARENT)
    .backgroundColor(Color.White)
  }

  updateBoxValues(input: string) {
    let newBoxValues: string[] = ['', '', '', ''];
    for (let i = 0; i < 4; i++) {
      newBoxValues[i] = input[i] || '';
    }
    this.boxValues = newBoxValues;
  }
}

@Component
export struct Box {
  @Prop value: string;
  @Prop isActive: boolean = false;
  @Prop isError: boolean = false;

  build() {
    Text(this.value.toUpperCase())
      .fontSize(20)
      .fontWeight(FontWeight.Bold)
      .textAlign(TextAlign.Center)
      .width(40)
      .height(40)
      .borderRadius(8)
      .fontColor(Color.Black)
      .border({ width: 1.5, color: this.isError ? Color.Red : (this.isActive ? Color.Blue : Color.Gray), radius: 8 })
      .backgroundColor('#F0F0F0')
  }
}
