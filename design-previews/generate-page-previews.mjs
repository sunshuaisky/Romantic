import { writeFileSync } from 'node:fs'
import { join } from 'node:path'

const OUT = new URL('.', import.meta.url).pathname

const C = {
  cream0: '#FFFDF9',
  cream1: '#FFF8EF',
  cream2: '#FFEFD9',
  card: '#FFFEFA',
  line: '#EFD6C8',
  line2: '#E4BCAE',
  text: '#613C42',
  soft: '#825B61',
  muted: '#A98272',
  primary: '#E95572',
  primaryDeep: '#C93455',
  primarySoft: '#FFE3EA',
  peach: '#FFC7AA',
  peachSoft: '#FFE3D1',
  honey: '#F5B84B',
  honeySoft: '#FFF0C2',
  mint: '#72C9AD',
  mintSoft: '#DAF6ED',
  sky: '#79B8F2',
  skySoft: '#DDECFF',
  lavender: '#B69BE8',
  lavenderSoft: '#EEE7FF',
  danger: '#D94758',
  dangerSoft: '#FFE0E3',
}

function defs() {
  return `
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
      <stop stop-color="${C.cream1}"/>
      <stop offset="0.55" stop-color="${C.cream0}"/>
      <stop offset="1" stop-color="${C.cream2}"/>
    </linearGradient>
    <linearGradient id="primary" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="${C.primary}"/>
      <stop offset="1" stop-color="#FF8FA3"/>
    </linearGradient>
    <filter id="shadow" x="-18%" y="-18%" width="136%" height="150%">
      <feDropShadow dx="0" dy="12" stdDeviation="13" flood-color="#9A5848" flood-opacity="0.14"/>
    </filter>
    <style>
      .nav { font: 800 17px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.text}; }
      .eyebrow { font: 700 13px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.soft}; }
      .title { font: 900 30px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.text}; }
      .h2 { font: 900 19px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.text}; }
      .label { font: 800 15px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.text}; }
      .body { font: 600 14px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.soft}; }
      .muted { font: 600 12px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.muted}; }
      .chip { font: 800 12px "PingFang SC", "Microsoft YaHei", sans-serif; }
      .button { font: 900 15px "PingFang SC", "Microsoft YaHei", sans-serif; }
      .num { font: 900 34px "PingFang SC", "Microsoft YaHei", sans-serif; fill: ${C.text}; }
      .tiny { font: 800 10px "PingFang SC", "Microsoft YaHei", sans-serif; }
    </style>
  </defs>`
}

function icon(kind, x, y, size = 22, color = C.primary) {
  const s = size
  const common = `stroke="${color}" stroke-width="${Math.max(2, size / 10)}" stroke-linecap="round" stroke-linejoin="round" fill="none"`
  const fill = `fill="${color}"`
  const icons = {
    heart: `<path d="M${x + s * 0.5} ${y + s * 0.86} C${x + s * 0.1} ${y + s * 0.54} ${x + s * 0.04} ${y + s * 0.26} ${x + s * 0.24} ${y + s * 0.14} C${x + s * 0.37} ${y + s * 0.06} ${x + s * 0.48} ${y + s * 0.12} ${x + s * 0.5} ${y + s * 0.24} C${x + s * 0.52} ${y + s * 0.12} ${x + s * 0.66} ${y + s * 0.06} ${x + s * 0.78} ${y + s * 0.14} C${x + s * 0.98} ${y + s * 0.27} ${x + s * 0.91} ${y + s * 0.55} ${x + s * 0.5} ${y + s * 0.86}Z" ${fill}/>` ,
    task: `<path d="M${x + 4} ${y + 6}h${s - 8}M${x + 4} ${y + s / 2}h${s - 8}M${x + 4} ${y + s - 6}h${s - 8}" ${common}/><path d="M${x + s - 8} ${y + 4}l4 4 7-8" ${common}/>` ,
    gift: `<rect x="${x + 3}" y="${y + 8}" width="${s - 6}" height="${s - 7}" rx="4" ${common}/><path d="M${x + s / 2} ${y + 8}v${s - 7}M${x + 3} ${y + s / 2}h${s - 6}M${x + s / 2} ${y + 8}c-7-6-10-8-12-5-3 5 6 6 12 5zM${x + s / 2} ${y + 8}c7-6 10-8 12-5 3 5-6 6-12 5z" ${common}/>` ,
    user: `<circle cx="${x + s / 2}" cy="${y + s * 0.36}" r="${s * 0.18}" ${common}/><path d="M${x + s * 0.18} ${y + s * 0.86}c3-10 9-15 16-15s13 5 16 15" ${common}/>` ,
    plus: `<path d="M${x + s / 2} ${y + 5}v${s - 10}M${x + 5} ${y + s / 2}h${s - 10}" ${common}/>` ,
    chevron: `<path d="M${x + s * 0.36} ${y + s * 0.22}l${s * 0.28} ${s * 0.28}-${s * 0.28} ${s * 0.28}" ${common}/>` ,
    copy: `<rect x="${x + 7}" y="${y + 3}" width="${s - 10}" height="${s - 10}" rx="3" ${common}/><rect x="${x + 3}" y="${y + 8}" width="${s - 10}" height="${s - 10}" rx="3" ${common}/>` ,
    send: `<path d="M${x + 3} ${y + s / 2}l${s - 5}-${s / 2 + -2}-${s * 0.32} ${s - 5}-${s * 0.12}-${s * 0.34}-${s * 0.38}-${s * 0.12}z" ${common}/>` ,
    star: `<path d="M${x + s / 2} ${y + 3}l${s * 0.13} ${s * 0.3} ${s * 0.32} 0.02-${s * 0.25} ${s * 0.2} ${s * 0.09} ${s * 0.31}-${s * 0.28}-${s * 0.17}-${s * 0.28} ${s * 0.17} ${s * 0.09}-${s * 0.31}-${s * 0.25}-${s * 0.2} ${s * 0.32}-${s * 0.02}z" ${fill}/>` ,
    calendar: `<rect x="${x + 3}" y="${y + 5}" width="${s - 6}" height="${s - 6}" rx="5" ${common}/><path d="M${x + 7} ${y + 3}v6M${x + s - 7} ${y + 3}v6M${x + 3} ${y + 12}h${s - 6}" ${common}/>` ,
    coin: `<circle cx="${x + s / 2}" cy="${y + s / 2}" r="${s * 0.38}" ${common}/><path d="M${x + s / 2} ${y + s * 0.28}v${s * 0.44}M${x + s * 0.38} ${y + s * 0.38}h${s * 0.24}" ${common}/>` ,
    edit: `<path d="M${x + 5} ${y + s - 6}l5-1 ${s - 11}-${s - 11}c2-2 5 1 3 3L${x + 10} ${y + s - 7}z" ${common}/>` ,
    check: `<path d="M${x + 4} ${y + s * 0.55}l${s * 0.22} ${s * 0.22} ${s * 0.5}-${s * 0.55}" ${common}/>` ,
    close: `<path d="M${x + 6} ${y + 6}l${s - 12} ${s - 12}M${x + s - 6} ${y + 6}l-${s - 12} ${s - 12}" ${common}/>` ,
    info: `<circle cx="${x + s / 2}" cy="${y + s / 2}" r="${s * 0.38}" ${common}/><path d="M${x + s / 2} ${y + s * 0.45}v${s * 0.25}M${x + s / 2} ${y + s * 0.28}h.1" ${common}/>` ,
  }
  return icons[kind] || icons.heart
}

function card(x, y, w, h, inner = '', opts = {}) {
  const fill = opts.fill || C.card
  const stroke = opts.stroke || C.line
  const dash = opts.dash ? ` stroke-dasharray="${opts.dash}"` : ''
  return `<g filter="url(#shadow)"><rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${opts.r || 30}" fill="${fill}" stroke="${stroke}"${dash}/>${inner}</g>`
}

function well(x, y, kind, bg = C.primarySoft, color = C.primary) {
  return `<rect x="${x}" y="${y}" width="46" height="46" rx="17" fill="${bg}" stroke="${color}" stroke-opacity="0.12"/>${icon(kind, x + 12, y + 12, 22, color)}`
}

function chip(x, y, text, bg = C.primarySoft, color = C.primaryDeep, w = 78) {
  return `<rect x="${x}" y="${y}" width="${w}" height="30" rx="15" fill="${bg}" stroke="${color}" stroke-opacity="0.18"/><text x="${x + w / 2}" y="${y + 20}" text-anchor="middle" class="chip" fill="${color}">${text}</text>`
}

function button(x, y, w, text, variant = 'primary') {
  const primary = variant === 'primary'
  const fill = primary ? 'url(#primary)' : variant === 'danger' ? C.dangerSoft : C.primarySoft
  const stroke = primary ? 'none' : variant === 'danger' ? C.danger : C.primary
  const color = primary ? C.cream0 : variant === 'danger' ? C.danger : C.primaryDeep
  return `<rect x="${x}" y="${y}" width="${w}" height="48" rx="24" fill="${fill}" stroke="${stroke}" stroke-opacity="${primary ? 0 : 0.18}"/><text x="${x + w / 2}" y="${y + 30}" text-anchor="middle" class="button" fill="${color}">${text}</text>`
}

function nav(title, back = false) {
  return `${back ? `<path d="M34 58l-10 10 10 10" stroke="${C.text}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" fill="none"/>` : ''}
  <text x="215" y="74" text-anchor="middle" class="nav">${title}</text>`
}

function tabbar(active) {
  const items = [
    ['home', 'heart', '首页'],
    ['task', 'task', '任务'],
    ['gift', 'gift', '礼物'],
    ['me', 'user', '我的'],
  ]
  return `<g>
    <rect x="48" y="858" width="334" height="52" rx="26" fill="${C.cream0}" stroke="${C.line}"/>
    ${items.map(([key, kind, label], i) => {
      const x = 70 + i * 83
      const on = key === active
      return `<circle cx="${x + 20}" cy="884" r="20" fill="${on ? 'url(#primary)' : C.cream1}"/>
      ${icon(kind, x + 10, 874, 20, on ? C.cream0 : C.muted)}
      <text x="${x + 20}" y="914" text-anchor="middle" class="tiny" fill="${on ? C.primaryDeep : C.muted}">${label}</text>`
    }).join('')}
  </g>`
}

function bg() {
  return `<rect width="430" height="932" rx="36" fill="#2E2526"/><rect x="12" y="12" width="406" height="908" rx="32" fill="url(#bg)"/>
  <circle cx="58" cy="92" r="94" fill="${C.primarySoft}" opacity="0.58"/>
  <circle cx="372" cy="160" r="92" fill="${C.mintSoft}" opacity="0.66"/>
  <circle cx="350" cy="812" r="132" fill="${C.honeySoft}" opacity="0.44"/>`
}

function phone(title, active, body, opts = {}) {
  return `<svg width="430" height="932" viewBox="0 0 430 932" fill="none" xmlns="http://www.w3.org/2000/svg">
  ${defs()}
  ${bg()}
  ${nav(title, opts.back)}
  ${body}
  ${active ? tabbar(active) : ''}
</svg>`
}

function loginPhone(body) {
  return `<svg width="430" height="932" viewBox="0 0 430 932" fill="none" xmlns="http://www.w3.org/2000/svg">
  ${defs()}
  ${bg()}
  ${body}
</svg>`
}

const screens = {
  '04-page-home-refined.svg': phone('首页', 'home', `
    <text x="34" y="112" class="eyebrow">今天也要把喜欢说出来</text>
    <text x="34" y="150" class="title">情侣专属空间</text>
    ${chip(300, 118, '已绑定', C.primarySoft, C.primaryDeep, 74)}
    ${card(34, 178, 362, 214, `
      <circle cx="118" cy="250" r="42" fill="${C.primarySoft}"/><circle cx="118" cy="250" r="34" fill="${C.peach}"/><text x="118" y="259" text-anchor="middle" class="h2" fill="${C.cream0}">我</text>
      <circle cx="312" cy="250" r="42" fill="${C.skySoft}"/><circle cx="312" cy="250" r="34" fill="${C.sky}"/><text x="312" y="259" text-anchor="middle" class="h2" fill="${C.cream0}">TA</text>
      ${icon('heart', 196, 226, 38, C.primary)}
      <text x="54" y="333" class="muted">在一起</text><text x="54" y="367" class="num">128</text><text x="122" y="367" class="label">天</text>
      <rect x="242" y="320" width="122" height="44" rx="22" fill="${C.honeySoft}" stroke="${C.honey}" stroke-opacity="0.22"/>
      ${icon('coin', 258, 331, 20, C.honey)}<text x="286" y="348" class="label">260 积分</text>
    `)}
    ${card(34, 420, 362, 104, `
      ${well(58, 449, 'task', C.mintSoft, C.mint)}
      <text x="120" y="466" class="label">3 件待处理</text><text x="120" y="493" class="muted">任务确认、礼物定价和兑换请求</text>
      ${icon('chevron', 354, 461, 20, C.muted)}
    `)}
    <text x="34" y="578" class="h2">今天的小任务</text>
    ${card(34, 604, 362, 88, `
      ${well(58, 625, 'heart', C.primarySoft, C.primary)}
      <text x="120" y="644" class="label">给 TA 发一句夸夸</text><text x="120" y="670" class="muted">完成后 +10 蜂蜜积分</text>
      ${chip(304, 633, '+10', C.honeySoft, '#855A08', 58)}
    `)}
    <text x="34" y="740" class="h2">愿望礼物</text>
    ${card(34, 766, 362, 74, `
      ${well(58, 780, 'gift', C.skySoft, C.sky)}
      <text x="120" y="799" class="label">周末甜品券</text><text x="120" y="823" class="muted">还差 40 积分可兑换</text>
    `)}
  `),

  '05-page-couple-bind.svg': phone('情侣绑定', null, `
    <text x="34" y="112" class="eyebrow">只需要一步，把两个人连在一起</text>
    <text x="34" y="150" class="title">邀请或接受邀请</text>
    <rect x="34" y="178" width="362" height="58" rx="29" fill="${C.card}" stroke="${C.line}"/>
    <rect x="42" y="186" width="173" height="42" rx="21" fill="url(#primary)"/>
    <text x="128" y="212" text-anchor="middle" class="button" fill="${C.cream0}">邀请对方</text>
    <text x="306" y="212" text-anchor="middle" class="button" fill="${C.muted}">接受邀请</text>
    ${card(54, 270, 322, 226, `
      <circle cx="215" cy="330" r="38" fill="${C.primarySoft}"/>${icon('send', 197, 312, 36, C.primary)}
      <text x="215" y="392" text-anchor="middle" class="h2">生成 6 位邀请码</text>
      <text x="215" y="420" text-anchor="middle" class="body">分享给 TA，有效期到今晚 23:59</text>
      ${button(96, 448, 238, '生成邀请码', 'primary')}
    `)}
    ${card(54, 530, 322, 176, `
      <text x="86" y="572" class="label">邀请码</text>
      ${['R','O','M','2','6','K'].map((d, i) => `<rect x="${86 + i * 38}" y="594" width="30" height="42" rx="12" fill="${C.cream1}" stroke="${C.line2}"/><text x="${101 + i * 38}" y="622" text-anchor="middle" class="label">${d}</text>`).join('')}
      ${button(86, 654, 112, '复制', 'secondary')}
      ${button(214, 654, 112, '分享', 'primary')}
    `)}
    <text x="54" y="760" class="muted">接受邀请状态下，输入框会自动跳到下一格。</text>
  `, { back: true }),

  '06-page-task-list.svg': phone('任务中心', 'task', `
    <text x="34" y="112" class="eyebrow">把爱变成可完成的小事</text>
    <text x="34" y="150" class="title">任务中心</text>
    ${button(284, 112, 112, '新建', 'primary')}
    ${card(34, 178, 362, 70, `
      <rect x="48" y="192" width="86" height="42" rx="21" fill="url(#primary)"/><text x="91" y="218" text-anchor="middle" class="button" fill="${C.cream0}">待完成</text>
      <text x="196" y="218" text-anchor="middle" class="button" fill="${C.muted}">待确认</text>
      <text x="306" y="218" text-anchor="middle" class="button" fill="${C.muted}">已完成</text>
    `)}
    ${card(34, 280, 362, 122, `
      ${well(58, 306, 'heart', C.primarySoft, C.primary)}
      <text x="120" y="323" class="label">今晚一起散步 20 分钟</text><text x="120" y="350" class="muted">截止 21:30 · TA 发布</text>
      ${chip(120, 366, '+20 积分', C.honeySoft, '#855A08', 92)}${button(300, 342, 72, '完成', 'secondary')}
    `)}
    ${card(34, 424, 362, 112, `
      ${well(58, 449, 'calendar', C.skySoft, C.sky)}
      <text x="120" y="466" class="label">整理旅行照片</text><text x="120" y="493" class="muted">完成后请 TA 确认</text>
      ${chip(288, 456, '待确认', C.skySoft, '#3D74A7', 78)}
    `)}
    ${card(34, 558, 362, 112, `
      ${well(58, 583, 'check', C.mintSoft, C.mint)}
      <text x="120" y="600" class="label">早安拥抱</text><text x="120" y="627" class="muted">今天 08:24 已完成</text>
      ${chip(300, 590, '已完成', C.mintSoft, '#2F755F', 72)}
    `)}
  `),

  '07-page-task-create.svg': phone('创建任务', null, `
    <text x="34" y="112" class="eyebrow">设定一个小小的甜蜜挑战</text>
    <text x="34" y="150" class="title">新建任务</text>
    ${card(34, 182, 362, 92, `<text x="58" y="218" class="muted">任务名称</text><text x="58" y="250" class="label">一起做晚饭</text>${icon('edit', 350, 222, 22, C.muted)}`)}
    ${card(34, 294, 362, 128, `<text x="58" y="330" class="muted">任务说明</text><text x="58" y="362" class="body">写清楚完成条件，TA 会更容易行动。</text><text x="58" y="392" class="muted">最多 120 字</text>`)}
    ${card(34, 442, 362, 86, `${well(58, 462, 'coin', C.honeySoft, C.honey)}<text x="120" y="480" class="label">奖励积分</text><text x="120" y="506" class="muted">建议 10 到 50 分</text><text x="330" y="493" class="num">20</text>`)}
    ${card(34, 548, 362, 86, `${well(58, 568, 'calendar', C.skySoft, C.sky)}<text x="120" y="586" class="label">截止时间</text><text x="120" y="612" class="muted">今晚 21:30</text>${icon('chevron', 354, 580, 20, C.muted)}`)}
    ${button(34, 790, 362, '保存任务', 'primary')}
  `, { back: true }),

  '08-page-task-detail.svg': phone('任务详情', null, `
    ${card(34, 112, 362, 220, `
      ${chip(58, 138, '待完成', C.primarySoft, C.primaryDeep, 74)}
      <text x="58" y="196" class="title">今晚一起散步 20 分钟</text>
      <text x="58" y="236" class="body">完成后拍一张路边小花或夜景，作为今天的纪念。</text>
      ${chip(58, 276, '+20 积分', C.honeySoft, '#855A08', 92)}
      ${chip(166, 276, '21:30 前', C.skySoft, '#3D74A7', 84)}
    `)}
    ${card(34, 362, 362, 104, `${well(58, 390, 'user', C.primarySoft, C.primary)}<text x="120" y="408" class="label">发布人</text><text x="120" y="434" class="muted">TA · 今天 10:42</text>`)}
    ${card(34, 494, 362, 146, `<text x="58" y="534" class="h2">完成凭证</text><rect x="58" y="556" width="306" height="54" rx="20" fill="${C.cream1}" stroke="${C.line}"/><text x="82" y="590" class="muted">添加文字或图片说明</text>${icon('plus', 332, 572, 18, C.muted)}`)}
    ${button(34, 790, 362, '标记完成', 'primary')}
  `, { back: true }),

  '09-page-gift-list.svg': phone('礼物商城', 'gift', `
    <text x="34" y="112" class="eyebrow">愿望要被看见，也要知道还差多少</text>
    <text x="34" y="150" class="title">礼物商城</text>
    ${button(284, 112, 112, '添加', 'primary')}
    ${card(34, 178, 362, 84, `${well(58, 197, 'coin', C.honeySoft, C.honey)}<text x="120" y="215" class="label">我的积分</text><text x="120" y="240" class="muted">可兑换 2 个愿望</text><text x="316" y="233" class="num">260</text>`)}
    <text x="34" y="316" class="h2">待确认</text>
    ${card(34, 342, 362, 94, `${well(58, 366, 'gift', C.primarySoft, C.primary)}<text x="120" y="384" class="label">周末电影兑换</text><text x="120" y="410" class="muted">TA 正在等待你确认</text>${button(298, 366, 74, '处理', 'secondary')}`)}
    <text x="34" y="490" class="h2">可兑换</text>
    ${card(34, 516, 172, 148, `${well(58, 540, 'gift', C.honeySoft, C.honey)}<text x="58" y="610" class="label">奶茶券</text><text x="58" y="636" class="muted">80 积分 · 剩 3</text>`)}
    ${card(224, 516, 172, 148, `${well(248, 540, 'heart', C.primarySoft, C.primary)}<text x="248" y="610" class="label">甜品券</text><text x="248" y="636" class="muted">差 40 积分</text>`)}
    ${button(34, 720, 362, '查看兑换记录', 'secondary')}
  `),

  '10-page-gift-create.svg': phone('添加礼物', null, `
    <text x="34" y="112" class="eyebrow">把一个小愿望放进礼物柜</text>
    <text x="34" y="150" class="title">添加礼物</text>
    ${card(34, 182, 362, 118, `<rect x="58" y="210" width="72" height="72" rx="24" fill="${C.primarySoft}" stroke="${C.primary}" stroke-opacity="0.12"/>${icon('plus', 82, 234, 24, C.primary)}<text x="150" y="232" class="label">上传礼物图片</text><text x="150" y="260" class="muted">建议正方形，画面清楚</text>`)}
    ${card(34, 324, 362, 82, `<text x="58" y="358" class="muted">礼物名称</text><text x="58" y="386" class="label">周末甜品券</text>`)}
    ${card(34, 426, 362, 116, `<text x="58" y="460" class="muted">描述</text><text x="58" y="490" class="body">写下兑换后会发生什么，别让 TA 猜。</text>`)}
    ${card(34, 562, 362, 86, `${well(58, 582, 'gift', C.skySoft, C.sky)}<text x="120" y="600" class="label">库存数量</text><text x="120" y="626" class="muted">1 件</text>${icon('chevron', 354, 594, 20, C.muted)}`)}
    ${button(34, 790, 362, '保存礼物', 'primary')}
  `, { back: true }),

  '11-page-gift-detail.svg': phone('礼物详情', null, `
    ${card(34, 112, 362, 248, `<rect x="58" y="138" width="314" height="128" rx="28" fill="${C.peachSoft}" stroke="${C.line}"/>${icon('gift', 188, 174, 54, C.primary)}<text x="58" y="306" class="title">周末甜品券</text><text x="58" y="334" class="body">兑换后一起去选一家新甜品店。</text>`)}
    ${card(34, 388, 362, 94, `${well(58, 412, 'coin', C.honeySoft, C.honey)}<text x="120" y="430" class="label">兑换价格</text><text x="120" y="456" class="muted">你当前有 260 积分</text><text x="316" y="444" class="num">120</text>`)}
    ${card(34, 506, 362, 92, `${well(58, 530, 'gift', C.skySoft, C.sky)}<text x="120" y="548" class="label">库存</text><text x="120" y="574" class="muted">剩余 2 件 · 每次最多 1 件</text>`)}
    ${card(34, 626, 362, 86, `<text x="58" y="660" class="label">待确认兑换</text><text x="58" y="686" class="muted">TA 提交了 1 个兑换请求</text>${button(292, 645, 80, '确认', 'secondary')}`)}
    ${button(34, 790, 362, '立即兑换', 'primary')}
  `, { back: true }),

  '12-page-gift-exchanges.svg': phone('兑换记录', null, `
    <text x="34" y="112" class="eyebrow">每一次兑换都保留一条小记录</text>
    <text x="34" y="150" class="title">兑换记录</text>
    ${card(34, 178, 362, 70, `<rect x="48" y="192" width="86" height="42" rx="21" fill="url(#primary)"/><text x="91" y="218" text-anchor="middle" class="button" fill="${C.cream0}">全部</text><text x="196" y="218" text-anchor="middle" class="button" fill="${C.muted}">待确认</text><text x="306" y="218" text-anchor="middle" class="button" fill="${C.muted}">已完成</text>`)}
    ${card(34, 284, 362, 114, `${well(58, 310, 'gift', C.primarySoft, C.primary)}<text x="120" y="328" class="label">周末电影</text><text x="120" y="354" class="muted">今天 18:20 · 等待确认</text>${chip(286, 322, '待确认', C.skySoft, '#3D74A7', 78)}`)}
    ${card(34, 422, 362, 114, `${well(58, 448, 'check', C.mintSoft, C.mint)}<text x="120" y="466" class="label">奶茶兑换券</text><text x="120" y="492" class="muted">昨天 20:12 · 已确认</text>${chip(292, 460, '已完成', C.mintSoft, '#2F755F', 74)}`)}
    ${card(34, 560, 362, 114, `${well(58, 586, 'close', C.dangerSoft, C.danger)}<text x="120" y="604" class="label">夜宵券</text><text x="120" y="630" class="muted">5 月 20 日 · 已取消</text>${chip(304, 598, '取消', C.dangerSoft, C.danger, 58)}`)}
  `, { back: true }),

  '13-page-me.svg': phone('我的', 'me', `
    ${card(34, 112, 362, 150, `<circle cx="92" cy="166" r="42" fill="${C.primarySoft}"/><circle cx="92" cy="166" r="34" fill="${C.peach}"/><text x="92" y="175" text-anchor="middle" class="h2" fill="${C.cream0}">我</text><text x="150" y="158" class="title">小桃子</text><text x="150" y="190" class="body">已和 TA 绑定 128 天</text>${chip(150, 210, '情侣空间', C.primarySoft, C.primaryDeep, 88)}`)}
    ${card(34, 292, 362, 94, `${well(58, 316, 'coin', C.honeySoft, C.honey)}<text x="120" y="334" class="label">积分账户</text><text x="120" y="360" class="muted">任务奖励和礼物兑换</text><text x="316" y="348" class="num">260</text>`)}
    ${card(34, 416, 362, 74, `${well(58, 430, 'gift', C.skySoft, C.sky)}<text x="120" y="456" class="label">我的礼物</text>${icon('chevron', 354, 440, 20, C.muted)}`)}
    ${card(34, 506, 362, 74, `${well(58, 520, 'calendar', C.lavenderSoft, C.lavender)}<text x="120" y="546" class="label">纪念日设置</text>${icon('chevron', 354, 530, 20, C.muted)}`)}
    ${card(34, 596, 362, 74, `${well(58, 610, 'info', C.mintSoft, C.mint)}<text x="120" y="636" class="label">关于 Romantic</text>${icon('chevron', 354, 620, 20, C.muted)}`)}
    ${button(34, 748, 362, '退出登录', 'danger')}
  `),

  '14-page-about.svg': phone('关于', null, `
    <circle cx="215" cy="170" r="56" fill="${C.primarySoft}" stroke="${C.primary}" stroke-opacity="0.15"/>${icon('heart', 188, 143, 54, C.primary)}
    <text x="215" y="262" text-anchor="middle" class="title">Romantic</text>
    <text x="215" y="294" text-anchor="middle" class="body">把情侣日常变成可珍藏的小事</text>
    ${card(34, 340, 362, 128, `<text x="58" y="382" class="h2">设计理念</text><text x="58" y="414" class="body">温暖、清楚、轻松。每个任务和礼物都要让人愿意继续使用。</text>`)}
    ${card(34, 496, 362, 74, `${well(58, 510, 'info', C.skySoft, C.sky)}<text x="120" y="536" class="label">版本 1.0.0</text>`)}
    ${card(34, 586, 362, 74, `${well(58, 600, 'heart', C.primarySoft, C.primary)}<text x="120" y="626" class="label">隐私与使用说明</text>${icon('chevron', 354, 610, 20, C.muted)}`)}
  `, { back: true }),

  '15-page-login.svg': loginPhone(`
    <circle cx="215" cy="196" r="74" fill="${C.primarySoft}" opacity="0.28"/>
    <circle cx="215" cy="196" r="58" fill="${C.primarySoft}" opacity="0.72"/>
    <circle cx="215" cy="196" r="40" fill="url(#primary)" filter="url(#shadow)"/>
    ${icon('heart', 197, 178, 36, C.cream0)}

    <text x="215" y="310" text-anchor="middle" class="title">情侣专属空间</text>
    <text x="215" y="344" text-anchor="middle" class="body">登录后开启你们的甜蜜之旅</text>

    ${card(34, 402, 362, 62, `
      <circle cx="70" cy="433" r="16" fill="${C.primarySoft}"/>
      <rect x="64" y="423" width="12" height="20" rx="3" stroke="${C.primary}" stroke-width="2" fill="none"/>
      <path d="M68 426h4M68 440h4" stroke="${C.primary}" stroke-width="2" stroke-linecap="round"/>
      <text x="100" y="439" class="body" fill="${C.muted}">请输入手机号</text>
    `, { r: 18 })}

    ${card(34, 480, 362, 62, `
      <circle cx="70" cy="511" r="16" fill="${C.primarySoft}"/>
      <rect x="64" y="507" width="12" height="11" rx="3" stroke="${C.primary}" stroke-width="2" fill="none"/>
      <path d="M67 507v-4a3 3 0 0 1 6 0v4" stroke="${C.primary}" stroke-width="2" stroke-linecap="round" fill="none"/>
      <text x="100" y="517" class="body" fill="${C.muted}">请输入验证码</text>
      <text x="364" y="517" text-anchor="end" class="chip" fill="${C.primaryDeep}">获取验证码</text>
    `, { r: 18 })}

    ${button(34, 590, 362, '登录', 'primary')}
    <text x="215" y="842" text-anchor="middle" class="muted">登录即代表同意服务协议与隐私政策</text>
  `),
}

for (const [name, svg] of Object.entries(screens)) {
  writeFileSync(join(OUT, name), svg)
}

const html = `<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Romantic 页面设计图总览</title>
<style>
  body { margin: 0; background: #fff8ef; color: #613c42; font-family: "PingFang SC", "Microsoft YaHei", sans-serif; }
  header { padding: 36px 42px 18px; }
  h1 { margin: 0 0 8px; font-size: 34px; }
  p { margin: 0; color: #825b61; }
  main { display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 28px; padding: 24px 42px 48px; }
  figure { margin: 0; }
  img { width: 100%; border-radius: 24px; box-shadow: 0 16px 44px rgba(154, 88, 72, 0.18); background: #2e2526; }
  figcaption { padding: 12px 4px 0; font-weight: 800; }
</style>
<header>
  <h1>Romantic 页面设计图总览</h1>
  <p>12 个页面的细化稿，重点对齐按钮位置、图标、状态标签、输入区和底部导航。</p>
</header>
<main>
${Object.keys(screens).map(name => `<figure><img src="./${name}" alt="${name}"><figcaption>${name.replace('.svg', '')}</figcaption></figure>`).join('\n')}
</main>
</html>`

writeFileSync(join(OUT, 'all-pages-overview.html'), html)
