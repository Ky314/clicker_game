import { Controller } from "@hotwired/stimulus"

// クッキークリッカーの画面を動かすコントローラー
// サーバー（GameController）が正しい値を持ち、画面側は毎秒の自動生産を滑らかに見せるだけ
export default class extends Controller {
  static targets = [ "points", "perClick", "perSecond", "clicks", "cookie", "item", "message" ]
  static values = {
    state: Object,
    stateUrl: String,
    clickUrl: String,
    buyUrl: String,
    syncInterval: { type: Number, default: 10000 }
  }

  connect() {
    this.pendingClicks = 0
    this.applyState(this.stateValue)
    this.ticker = setInterval(() => this.render(), 100)
    this.syncer = setInterval(() => this.sync(), this.syncIntervalValue)
  }

  disconnect() {
    clearInterval(this.ticker)
    clearInterval(this.syncer)
  }

  // クッキーをクリック
  async click(event) {
    event.preventDefault()
    this.pendingClicks += 1
    this.spawnFloatingText(event, `+${this.format(this.state.points_per_click)}`)
    this.cookieTarget.classList.remove("cookie--pop")
    void this.cookieTarget.offsetWidth // アニメーションを再生し直す
    this.cookieTarget.classList.add("cookie--pop")
    this.render()

    try {
      const state = await this.post(this.clickUrlValue)
      this.pendingClicks -= 1
      this.applyState(state)
    } catch (error) {
      this.pendingClicks -= 1
      this.showMessage(error.message, true)
      this.render()
    }
  }

  // アイテムを購入
  async buy(event) {
    event.preventDefault()
    const id = event.currentTarget.dataset.itemId
    const button = event.currentTarget
    button.disabled = true

    try {
      const state = await this.post(this.buyUrlValue.replace(":id", id))
      this.applyState(state)
      this.showMessage(state.message)
    } catch (error) {
      if (error.state) this.applyState(error.state)
      this.showMessage(error.message, true)
    }
  }

  async sync() {
    if (this.pendingClicks > 0) return
    try {
      const response = await fetch(this.stateUrlValue, { headers: { Accept: "application/json" } })
      if (response.ok) this.applyState(await response.json())
    } catch {
      // 通信できないときは次回に再試行する
    }
  }

  applyState(state) {
    this.state = state
    this.syncedAt = performance.now()
    this.render()
  }

  // 画面上の現在値（サーバーの値 + 送信中のクリック + 前回同期からの自動生産）
  get currentPoints() {
    const elapsed = (performance.now() - this.syncedAt) / 1000
    return this.state.points +
      this.pendingClicks * this.state.points_per_click +
      Math.floor(elapsed * this.state.points_per_second)
  }

  render() {
    if (!this.state) return
    const points = this.currentPoints

    this.pointsTarget.textContent = this.format(points)
    this.perClickTarget.textContent = this.format(this.state.points_per_click)
    this.perSecondTarget.textContent = this.format(this.state.points_per_second)
    this.clicksTarget.textContent = this.format(this.state.total_clicks + this.pendingClicks)
    document.title = `${this.format(points)} 枚 | クッキークリッカー`

    const items = new Map(this.state.items.map((item) => [ String(item.id), item ]))
    this.itemTargets.forEach((element) => {
      const item = items.get(element.dataset.itemId)
      if (!item) return
      element.querySelector("[data-role=price]").textContent = this.format(item.price)
      element.querySelector("[data-role=quantity]").textContent = item.quantity
      const affordable = points >= item.price
      element.classList.toggle("item--locked", !affordable)
      element.disabled = !affordable
    })
  }

  async post(url) {
    const token = document.querySelector("meta[name='csrf-token']")?.content
    const response = await fetch(url, {
      method: "POST",
      headers: { Accept: "application/json", "X-CSRF-Token": token }
    })
    const body = await response.json().catch(() => null)
    if (!response.ok) {
      const error = new Error(body?.error || "通信エラーが発生しました")
      error.state = body
      throw error
    }
    return body
  }

  showMessage(text, isError = false) {
    if (!text || !this.hasMessageTarget) return
    this.messageTarget.textContent = text
    this.messageTarget.classList.toggle("message--error", isError)
    this.messageTarget.classList.add("message--visible")
    clearTimeout(this.messageTimer)
    this.messageTimer = setTimeout(() => this.messageTarget.classList.remove("message--visible"), 2000)
  }

  spawnFloatingText(event, text) {
    const float = document.createElement("span")
    float.className = "floating-text"
    float.textContent = text
    const rect = this.cookieTarget.getBoundingClientRect()
    // キーボード操作のときはクッキーの中央に表示する
    const x = event.clientX || rect.left + rect.width / 2
    const y = event.clientY || rect.top + rect.height / 2
    float.style.left = `${x}px`
    float.style.top = `${y}px`
    document.body.appendChild(float)
    float.addEventListener("animationend", () => float.remove())
  }

  format(number) {
    return Number(number).toLocaleString("ja-JP")
  }
}
