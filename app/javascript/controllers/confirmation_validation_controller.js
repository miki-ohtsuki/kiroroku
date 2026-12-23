import { Controller } from "@hotwired/stimulus";

// 確認用パスワードの入力検証
export default class extends Controller {
  // 操作対象の要素を指定
  static targets = ["password", "confirmation", "error"];

  // 初期状態ではエラーを表示しない
  connect() {
    this.submitted = false;
  }

  // フォーム送信時に検証する
  validate(event) {
    this.submitted = true;

    if (!this.checkConfirmation()) {
      event.preventDefault();
    }
  }

  // 送信操作後は入力内容に応じて再検証する
  update() {
    if (this.submitted) {
      this.checkConfirmation();
    }
  }

  // 確認欄の空欄・不一致を判定する
  checkConfirmation() {
    let message = "";

    if (this.confirmationTarget.value === "") {
      message = "確認用パスワードを入力してください。";
    } else if (this.passwordTarget.value !== this.confirmationTarget.value) {
      message = "パスワードが一致しません。";
    }

    // エラーメッセージの表示・非表示
    this.errorTarget.textContent = message;
    this.errorTarget.classList.toggle("hidden", message === "");
    this.confirmationTarget.setAttribute(
      "aria-invalid",
      String(message !== ""),
    );

    return message === "";
  }
}
