// Copyright (c) 2026 Hachimi2333 — MIT License
pragma Singleton
import QtQuick
import LiquidGlass

QtObject {
    id: site
    property bool zh: Qt.locale().name.startsWith("zh")
    readonly property bool dark: GlassTheme.darkMode
    readonly property color paper: dark ? "#08090a" : "#fbfbfc"
    readonly property color ink: dark ? "#f4f4f5" : "#0b0b0c"
    readonly property color muted: dark ? "#a3a3ac" : "#66666e"
    readonly property color panel: dark ? "#0d0e10" : "#ffffff"
    readonly property color stage: dark ? "#141517" : "#ececee"
    readonly property color hover: dark ? "#16ffffff" : "#0e000000"
    readonly property color line: dark ? "#21ffffff" : "#160b0b0c"
    readonly property color rivet: dark ? "#52ffffff" : "#380a1428"
    readonly property FontLoader bodyFont: FontLoader { source: "../fonts/Geist.ttf" }
    readonly property FontLoader titleFont: FontLoader { source: "../fonts/CalSans.ttf" }
    readonly property string body: bodyFont.name
    readonly property string display: titleFont.name

    function tr(en, cn) { return zh ? cn : en }
    function title(entry) { return tr(entry.name, entry.cn) }
    function hint(entry) { return tr(entry.hint, entry.tip) }

    // Keep the catalogue and its full-size previews in the same order.
    readonly property var entries: [
        { type: "Button", name: "Button", cn: "按钮",
          hint: "Press and hold, then pull the button to one side.", tip: "按住按钮向一侧拖动，松手看它回弹。" },
        { type: "ActionButton", name: "Action Button", cn: "操作按钮",
          hint: "Start a deployment and watch the two parts join.", tip: "点击部署，看两部分如何融合并显示进度。" },
        { type: "Tabs", name: "Tabs", cn: "选项卡",
          hint: "Drag the lens across the time ranges.", tip: "拖动镜片切换时间范围，观察数字滚动。" },
        { type: "Badge", name: "Badge", cn: "徽标",
          hint: "Hover to speed up the scrolling label.", tip: "悬停在徽标上，加快文字滚动。" },
        { type: "SlideToConfirm", name: "Slide to Confirm", cn: "滑动确认",
          hint: "Slide all the way across to send. Release early to cancel.", tip: "向右滑到底发送，中途松手取消。" },
        { type: "Card", name: "Card", cn: "卡片",
          hint: "Drag the widgets across the bands of colour.", tip: "拖动小组件，观察背后的色带如何弯曲。" },
        { type: "ButtonGroup", name: "Button Group", cn: "按钮组",
          hint: "Switch alignment or move between the buttons.", tip: "切换对齐方式，观察相邻按钮的边缘。" },
        { type: "RangeSlider", name: "Slider", cn: "滑块",
          hint: "Drag the thumb to adjust the volume.", tip: "拖动滑块调整音量。" },
        { type: "Switch", name: "Switch", cn: "开关",
          hint: "Tap or drag the switch to change its state.", tip: "轻点或拖动开关，切换状态。" },
        { type: "Checkbox", name: "Checkbox", cn: "复选框",
          hint: "Choose the notifications you want to receive.", tip: "选择要接收的通知。" },
        { type: "Select", name: "Select", cn: "选择器",
          hint: "Open the list and pick a role with the arrow keys.", tip: "展开列表，用方向键选择角色。" },
        { type: "DropdownMenu", name: "Dropdown Menu", cn: "下拉菜单",
          hint: "Choose an action for the current document.", tip: "打开菜单，选择文档操作。" },
        { type: "Popover", name: "Popover", cn: "气泡弹层",
          hint: "Open the panel to adjust sharing permissions.", tip: "打开弹层，调整共享权限。" },
        { type: "Menu", name: "Menu", cn: "多级菜单",
          hint: "Open the submenu to move a file to another folder.", tip: "打开子菜单，选择文件夹。" },
        { type: "Dialog", name: "Dialog", cn: "对话框",
          hint: "Try confirming or cancelling a simulated deletion.", tip: "模拟删除操作，试试确认或取消。" },
        { type: "Toaster", name: "Toast", cn: "消息提示",
          hint: "Send several notifications, then expand the stack.", tip: "连续发送提示，展开消息堆叠。" },
        { type: "Search", name: "Search", cn: "搜索",
          hint: "Search across people and files, or filter by category.", tip: "输入关键词查找联系人和文件，或按类别筛选。" },
        { type: "Input", name: "Input", cn: "输入框",
          hint: "Enter an email address and press Return to validate it.", tip: "输入邮箱地址，按回车验证格式。" },
        { type: "Accordion", name: "Accordion", cn: "折叠面板",
          hint: "Expand a question to reveal its answer.", tip: "点击问题展开答案。" },
        { type: "DateReel", name: "Date Reel", cn: "日期滚轮",
          hint: "Drag a column or use the mouse wheel to choose a date.", tip: "拖动任意一列，或滚动鼠标滚轮选择日期。" },
        { type: "Carousel", name: "Carousel", cn: "轮播",
          hint: "Swipe through the collection or start playback.", tip: "左右拖动浏览，或开启自动播放。" },
        { type: "Sweep", name: "Sweep", cn: "扫光过渡",
          hint: "Choose a direction to sweep across the window.", tip: "选择方向，让玻璃波浪扫过整个窗口。" }
    ]
    property string query: ""
    property real scrollPosition: 0
    property int selected: 0
    property string page: "home"
    property bool busy: false
    signal notify(string message)
    signal confirmRequested()
    signal sweepRequested(string edge, Item origin, bool changeTheme)
    signal lean(Item origin, real amount)
    signal explore(Item origin)
    signal focusSearch()

    function navigate(destination) {
        if (busy) return
        if (destination === "catalog" && page !== "detail") scrollPosition = 0
        page = destination
    }
    function openExample(index) {
        if (busy) return
        selected = (index + entries.length) % entries.length
        page = "detail"
    }
}
