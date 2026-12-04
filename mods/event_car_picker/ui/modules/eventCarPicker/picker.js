(() => {
  if (window.beamngEventCarPicker) return
  const host = document.createElement("div")
  host.id = "beamng-event-car-picker"
  const root = host.attachShadow({mode: "open"})
  root.innerHTML = `
    <style>
      :host { all: initial; position: fixed; z-index: 1050; right: 1rem; top: 5rem; font: 500 15px/1.35 Roboto, Arial, sans-serif; color: white; }
      :host([hidden]), [hidden] { display: none !important }
      button { font: inherit; color: inherit; cursor: pointer; border: 0; border-radius: 4px; background: #293239; }
      button:hover, button:focus-visible { background: #40525d; outline: 2px solid #ff9a43; }
      #toggle { display: flex; align-items: center; gap: .55rem; padding: .55rem .8rem; max-width: min(27rem, 80vw); box-shadow: 0 1px 6px #0007; }
      #value { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; color: #ffd3ad; }
      #menu { margin: .4rem 0 0 auto; padding: .55rem; width: min(16rem, 80vw); border-radius: 5px; background: #20282df5; box-shadow: 0 3px 12px #0008; }
      #menu button { display: block; text-align: left; width: 100%; padding: .52rem .65rem; margin: .15rem 0; }
      #menu button:disabled { opacity: .45; cursor: default; }
      #note { display: block; padding: .35rem .5rem; color: #f4dbbb; font-size: .85rem; }
    </style>
    <button id="toggle" type="button" aria-label="Choose event car" aria-expanded="false"><strong>Event car</strong><span id="value"></span><span aria-hidden="true">▾</span></button>
    <div id="menu" hidden>
      <button id="browse" type="button">Browse cars…</button>
      <button id="current" type="button">Use my current build</button>
      <button id="reset" type="button">Use event default</button>
      <button id="close" type="button">Close</button>
      <span id="note" role="status" hidden></span>
    </div>`
  host.hidden = true
  document.body.appendChild(host)
  const el = id => root.getElementById(id)
  const call = action => window.bngApi.engineLua("extensions.eventCarPicker." + action + "()")
  const handlers = {toggle: "toggle", browse: "browse", current: "useCurrent", reset: "useDefault", close: "close"}
  for (const [id, action] of Object.entries(handlers)) el(id).addEventListener("click", () => call(action))
  const dismissOutside = event => {
    if (!host.hidden && !el("menu").hidden && !event.composedPath().includes(host)) call("close")
  }
  const dismissEscape = event => {
    if (event.key === "Escape" && !host.hidden && !el("menu").hidden) {
      event.preventDefault()
      event.stopImmediatePropagation()
      call("close")
    }
  }
  document.addEventListener("pointerdown", dismissOutside, true)
  window.addEventListener("keydown", dismissEscape, true)
  window.beamngEventCarPicker = {
    render(state) {
      host.hidden = !state.visible
      el("value").textContent = state.label
      el("toggle").title = "Choose event car · " + state.label
      el("toggle").setAttribute("aria-expanded", String(state.open))
      el("menu").hidden = !state.open
      el("current").disabled = !state.hasCurrent
      el("note").hidden = !state.note
      el("note").textContent = state.note || ""
    },
    destroy() {
      document.removeEventListener("pointerdown", dismissOutside, true)
      window.removeEventListener("keydown", dismissEscape, true)
      host.remove()
      delete window.beamngEventCarPicker
    }
  }
})()
