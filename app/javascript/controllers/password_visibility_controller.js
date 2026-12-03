import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="password-visibility"
export default class extends Controller {
  // 操作対象の要素を指定
  static targets = ["input", "eye", "eyeOff", "button"];

  // パスワードの表示・非表示を切り替える
  toggle() {
    if (this.inputTarget.type === "password") {
      this.inputTarget.type = "text";
      this.eyeTarget.classList.add("hidden");
      this.eyeOffTarget.classList.remove("hidden");
      this.buttonTarget.setAttribute("aria-label", "パスワードを隠す");
    } else {
      this.inputTarget.type = "password";
      this.eyeTarget.classList.remove("hidden");
      this.eyeOffTarget.classList.add("hidden");
      this.buttonTarget.setAttribute("aria-label", "パスワードを表示する");
    }
  }
}
