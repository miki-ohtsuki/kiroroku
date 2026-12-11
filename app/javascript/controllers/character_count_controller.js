import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["input", "count"];

  connect() {
    this.update();
  }

  update() {
    const length = this.inputTarget.value.length;
    const maxLength = this.inputTarget.maxLength;

    this.countTarget.textContent = `${length} / ${maxLength}文字`;
  }
}
