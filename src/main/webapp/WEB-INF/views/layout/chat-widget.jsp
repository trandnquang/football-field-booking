<%--
  Widget chatbot Kèo Sân (Alpine.js).
  Gọi POST /api/chat, hiển thị thẻ sân và thẻ đề xuất đặt sân dạng Match Ticket mini.
  Nút "Xác nhận đặt" gọi POST /api/chat/confirm-booking — giữ nguyên token & payload.
--%>
<div x-data="keosanChat()" class="fixed bottom-4 right-4 z-50">
    <%-- Nút mở chat --%>
    <button x-show="!open" @click="open = true" x-cloak
            class="inline-flex items-center gap-2.5 pl-3.5 pr-4 py-3 rounded-full bg-[#0B1220] text-white border border-emerald-400/40 shadow-2xl hover:bg-[#064E3B] hover:scale-105 transition-all cursor-pointer"
            aria-label="Mở trợ lý Kèo Sân">
        <span class="w-8 h-8 rounded-full bg-[#16A34A] flex items-center justify-center">
            <i data-lucide="bot" class="w-4 h-4 text-white"></i>
        </span>
        <span class="text-sm font-bold hidden sm:inline">Trợ lý Kèo Sân</span>
    </button>

    <%-- Khung chat --%>
    <div x-show="open" x-cloak
         x-transition:enter="transition ease-out duration-200"
         x-transition:enter-start="opacity-0 translate-y-3 scale-95"
         x-transition:enter-end="opacity-100 translate-y-0 scale-100"
         class="ks-card shadow-2xl w-[92vw] max-w-[390px] h-[72vh] max-h-[580px] flex flex-col overflow-hidden">
        <%-- Header tối Stadium Night --%>
        <div class="bg-[#0B1220] text-white px-4 py-3 flex items-center justify-between border-b border-white/10">
            <div class="flex items-center gap-2.5">
                <span class="w-8 h-8 rounded-lg bg-[#16A34A] flex items-center justify-center shrink-0">
                    <i data-lucide="bot" class="w-4 h-4 text-white"></i>
                </span>
                <div>
                    <div class="font-display text-lg font-extrabold uppercase tracking-wide leading-none">Trợ lý Kèo Sân</div>
                    <div class="text-[11px] text-emerald-300 flex items-center gap-1 mt-0.5">
                        <span class="w-1.5 h-1.5 rounded-full bg-[#22C55E]"></span>
                        <span>Dữ liệu sân &amp; lịch trống thật</span>
                    </div>
                </div>
            </div>
            <button type="button" @click="open = false"
                    class="w-8 h-8 rounded-lg text-slate-300 hover:text-white hover:bg-white/10 flex items-center justify-center transition-colors"
                    aria-label="Đóng chat">
                <i data-lucide="x" class="w-4 h-4"></i>
            </button>
        </div>

        <%-- Nội dung tin nhắn --%>
        <div class="flex-1 overflow-y-auto p-3.5 space-y-3 bg-[var(--ks-bg)]" x-ref="msgBox">
            <template x-for="(msg, idx) in messages" :key="idx">
                <div class="space-y-2">
                    <div :class="msg.role === 'user' ? 'flex justify-end' : 'flex justify-start'">
                        <div :class="msg.role === 'user'
                                ? 'max-w-[85%] rounded-2xl rounded-br-sm px-3.5 py-2.5 text-sm bg-[#16A34A] text-white shadow-sm'
                                : 'max-w-[88%] rounded-2xl rounded-bl-sm px-3.5 py-2.5 text-sm bg-[var(--ks-surface)] text-[var(--ks-text)] border border-[var(--ks-border)] shadow-sm'">
                            <span class="chat-bubble-text" x-text="msg.text"></span>
                        </div>
                    </div>

                    <%-- Thẻ sân mini --%>
                    <template x-if="msg.cards && msg.cards.length">
                        <div class="space-y-2 pl-1">
                            <template x-for="card in msg.cards" :key="card.id">
                                <a :href="'${pageContext.request.contextPath}/fields/detail?id=' + card.id"
                                   class="flex overflow-hidden rounded-xl bg-[var(--ks-surface)] border border-[var(--ks-border)] hover:border-[#16A34A] shadow-sm transition-colors">
                                    <div class="w-24 shrink-0 bg-[#0B1220]">
                                        <img :src="card.imageUrl || getFieldFallbackUrl('${pageContext.request.contextPath}', card.id)"
                                             :data-fallback="getFieldFallbackUrl('${pageContext.request.contextPath}', card.id)"
                                             onerror="imgFallback(this)"
                                             class="h-full w-full object-cover" alt="">
                                    </div>
                                    <div class="p-2.5 min-w-0 flex-1 space-y-1">
                                        <div class="font-bold text-xs sm:text-sm leading-tight truncate" x-text="card.name"></div>
                                        <div class="text-[11px] text-[var(--ks-text-muted)] ks-num">
                                            Sân <span x-text="card.size"></span> · <span x-text="card.district"></span>
                                            <template x-if="card.reviewCount > 0">
                                                <span class="text-[#F97316] font-semibold"> · ★ <span x-text="card.avgRating"></span></span>
                                            </template>
                                        </div>
                                        <div class="text-[11px] font-semibold ks-num">
                                            <span class="text-[#16A34A]" x-text="formatVND(card.priceNormal) + '/h'"></span>
                                            <span class="text-[var(--ks-text-muted)]"> · </span>
                                            <span class="text-[#F97316]" x-text="'Vàng ' + formatVND(card.pricePeak)"></span>
                                        </div>
                                    </div>
                                </a>
                            </template>
                        </div>
                    </template>

                    <%-- Match Ticket mini cho đề xuất đặt sân --%>
                    <template x-if="msg.proposal">
                        <div class="rounded-xl bg-[var(--ks-surface)] border border-[var(--ks-border)] border-l-4 border-l-[#F97316] shadow-md p-3.5 space-y-2.5">
                            <div class="flex items-center justify-between gap-2 pb-2 border-b border-[var(--ks-border)]">
                                <span class="text-[11px] font-bold uppercase tracking-wider text-[#F97316] flex items-center gap-1">
                                    <i data-lucide="ticket" class="w-3.5 h-3.5"></i> Match Ticket Đề xuất
                                </span>
                                <span class="font-display text-lg font-extrabold text-[#16A34A] ks-num" x-text="formatVND(msg.proposal.totalPrice)"></span>
                            </div>
                            <div class="text-xs space-y-1 ks-num">
                                <div class="font-bold text-sm" x-text="msg.proposal.fieldName"></div>
                                <div class="text-[var(--ks-text-muted)]">
                                    <span x-text="msg.proposal.date"></span> ·
                                    <strong class="text-[var(--ks-text)]" x-text="msg.proposal.startTime + '–' + msg.proposal.endTime"></strong>
                                </div>
                            </div>
                            <button type="button" class="ks-btn ks-btn-peak ks-btn-sm w-full justify-center" :disabled="msg.proposalDone"
                                    @click="confirmBooking(msg)">
                                <span x-show="!msg.proposalDone">Xác nhận đặt sân này</span>
                                <span x-show="msg.proposalDone">Đã xử lý</span>
                            </button>
                            <div class="text-[11px] text-[var(--ks-text-muted)]">Lịch chỉ được tạo khi bạn bấm nút xác nhận.</div>
                        </div>
                    </template>
                </div>
            </template>

            <div x-show="loading" class="flex justify-start">
                <div class="rounded-2xl rounded-bl-sm px-3.5 py-2.5 text-xs bg-[var(--ks-surface)] border border-[var(--ks-border)] text-[var(--ks-text-muted)]">
                    Đang kiểm tra dữ liệu sân...
                </div>
            </div>
        </div>

        <%-- Câu hỏi gợi ý --%>
        <div class="px-3 pt-2 pb-1.5 flex flex-wrap gap-1.5 bg-[var(--ks-surface)] border-t border-[var(--ks-border)]">
            <template x-for="s in suggestions" :key="s">
                <button type="button"
                        class="px-2.5 py-1 rounded-full text-[11px] font-medium border border-[var(--ks-border)] bg-[var(--ks-surface-alt)] hover:border-[#16A34A] text-[var(--ks-text-secondary)] transition-colors cursor-pointer"
                        @click="send(s)" x-text="s"></button>
            </template>
        </div>

        <form class="p-3 flex gap-2 bg-[var(--ks-surface)] border-t border-[var(--ks-border)]" @submit.prevent="send(input)">
            <input type="text" x-model="input" maxlength="500"
                   class="ks-input flex-1" placeholder="Hỏi về sân, giá, lịch trống...">
            <button type="submit" class="ks-btn ks-btn-primary px-3.5" :disabled="loading" aria-label="Gửi">
                <i data-lucide="send" class="w-4 h-4"></i>
            </button>
        </form>
    </div>
</div>

<script>
function keosanChat() {
    return {
        open: false,
        loading: false,
        input: '',
        suggestions: [
            'Sân 5 trống tối nay ở Cầu Giấy?',
            'Sân 7 giờ vàng giá bao nhiêu?',
            'Hủy lịch trước bao lâu thì được hoàn cọc?'
        ],
        messages: [{
            role: 'model',
            text: 'Chào bạn! Mình là trợ lý của Kèo Sân. Bạn muốn tìm sân, xem giá hay kiểm tra lịch trống?',
            cards: [], proposal: null
        }],
        scrollDown() {
            this.$nextTick(() => { this.$refs.msgBox.scrollTop = this.$refs.msgBox.scrollHeight; });
        },
        async send(text) {
            text = (text || '').trim();
            if (!text || this.loading) return;
            this.messages.push({role: 'user', text: text, cards: [], proposal: null});
            this.input = '';
            this.loading = true;
            this.scrollDown();
            var history = this.messages.slice(0, -1).map(function (m) { return [m.role, m.text]; });
            try {
                var res = await fetch('${pageContext.request.contextPath}/api/chat', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({message: text, history: history})
                });
                var data = await res.json();
                this.messages.push({
                    role: 'model',
                    text: data.reply || 'Mình chưa trả lời được, bạn thử lại nhé.',
                    cards: data.fieldCards || [],
                    proposal: data.proposal || null,
                    proposalDone: false
                });
                if (data.suggestions) this.suggestions = data.suggestions;
            } catch (e) {
                this.messages.push({role: 'model', text: 'Kết nối đang trục trặc, bạn thử lại sau nhé.', cards: [], proposal: null});
            }
            this.loading = false;
            this.scrollDown();
            if (window.lucide) lucide.createIcons();
        },
        async confirmBooking(msg) {
            msg.proposalDone = true;
            try {
                var res = await fetch('${pageContext.request.contextPath}/api/chat/confirm-booking', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({token: msg.proposal.token})
                });
                var data = await res.json();
                if (data.success) {
                    this.messages.push({
                        role: 'model',
                        text: 'Đã đặt xong! Mã lịch ' + data.bookingCode + ', tổng ' + formatVND(data.totalPrice)
                            + '. Mình chuyển bạn sang trang thanh toán nhé.',
                        cards: [], proposal: null
                    });
                    this.scrollDown();
                    setTimeout(function () {
                        window.location.href = '${pageContext.request.contextPath}/payment?bookingId=' + data.bookingId;
                    }, 1200);
                } else {
                    this.messages.push({role: 'model', text: 'Chưa đặt được: ' + (data.error || 'lỗi không rõ'), cards: [], proposal: null});
                    msg.proposalDone = false;
                }
            } catch (e) {
                this.messages.push({role: 'model', text: 'Kết nối đang trục trặc, bạn thử lại sau nhé.', cards: [], proposal: null});
                msg.proposalDone = false;
            }
            this.scrollDown();
        }
    };
}
</script>
