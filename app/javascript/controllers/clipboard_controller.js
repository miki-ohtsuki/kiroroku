import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="clipboard"
export default class extends Controller {
  static targets = ["source", "message"];

  // 共有URLをクリップボードにコピーする
  async copy() {
    try {
      await navigator.clipboard.writeText(this.sourceTarget.value);
      this.messageTarget.textContent = "共有URLをコピーしました。";
    } catch {
      this.messageTarget.textContent =
        "コピーに失敗しました。URLを手動でコピーしてください。";
    }
  }
}
