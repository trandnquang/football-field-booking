<%--
  Widget chatbot Kèo Sân (Alpine.js).
  Gọi POST /api/chat, hiển thị thẻ sân và thẻ đề xuất đặt sân.
  Nút "Xác nhận đặt" gọi POST /api/chat/confirm-booking — chỉ khi
  người dùng bấm nút này thì lịch mới được tạo thật ở server.
--%>
<div x-data="keosanChat()" class="fixed bottom-4 right-4 z-50">
    <%-- Nút mở chat --%>
    <button x-show="!open" @click="open = true" x-cloak
            class="btn btn-primary btn-circle btn-lg shadow-xl" aria-label="Mở trợ lý Kèo Sân">
        <i data-lucide="message-circle" class="w-7 h-7"></i>
    </button>

    <%-- Khung chat --%>
    <div x-show="open" x-cloak
         class="card bg-base-100 shadow-2xl w-[92vw] max-w-sm h-[70vh] max-h-[560px] flex flex-col overflow-hidden border border-base-300">
        <div class="bg-primary text-primary-content px-4 py-3 flex items-center justify-between">
            <div class="flex items-center gap-2">
                <i data-lucide="bot" class="w-5 h-5"></i>
                <div>
                    <div class="font-bold leading-tight">Trợ lý Kèo Sân</div>
                    <div class="text-xs opacity-80">Trả lời dựa trên dữ liệu sân thật trên web</div>
                </div>
            </div>
            <button class="btn btn-ghost btn-sm btn-square text-primary-content" @click="open = false" aria-label="Đóng chat">
                <i data-lucide="x" class="w-5 h-5"></i>
            </button>
        </div>

        <div class="flex-1 overflow-y-auto p-3 space-y-3 bg-base-200" x-ref="msgBox">
            <template x-for="(msg, idx) in messages" :key="idx">
                <div>
                    <div :class="msg.role === 'user' ? 'chat chat-end' : 'chat chat-start'">
                        <div :class="msg.role === 'user' ? 'chat-bubble chat-bubble-primary' : 'chat-bubble'">
                            <span class="chat-bubble-text" x-text="msg.text"></span>
                        </div>
                    </div>
                    <%-- Thẻ sân mini --%>
                    <template x-if="msg.cards && msg.cards.length">
                        <div class="space-y-2 mt-2 ml-2">
                            <template x-for="card in msg.cards" :key="card.id">
                                <a :href="'${pageContext.request.contextPath}/fields/detail?id=' + card.id"
                                   class="card card-side bg-base-100 shadow-sm hover:shadow-md transition-shadow">
                                    <figure class="w-24 shrink-0">
                                        <img :src="card.imageUrl || '${pageContext.request.contextPath}/assets/img/field-placeholder.svg'"
                                             class="h-full w-full object-cover" alt="">
                                    </figure>
                                    <div class="card-body p-3 gap-1">
                                        <div class="font-semibold text-sm leading-tight" x-text="card.name"></div>
                                        <div class="text-xs opacity-70">
                                            Sân <span x-text="card.size"></span> · <span x-text="card.district"></span>
                                            <template x-if="card.reviewCount > 0">
                                                <span> · <span x-text="card.avgRating"></span> sao</span>
                                            </template>
                                        </div>
                                        <div class="text-xs">
                                            <span x-text="formatVND(card.priceNormal)"></span>/giờ ·
                                            giờ vàng <span x-text="formatVND(card.pricePeak)"></span>
                                        </div>
                                    </div>
                                </a>
                            </template>
                        </div>
                    </template>
                    <%-- Thẻ đề xuất đặt sân chờ xác nhận --%>
                    <template x-if="msg.proposal">
                        <div class="card bg-base-100 shadow-md mt-2 ml-2 border border-[oklch(var(--p)/0.4)]">
                            <div class="card-body p-3 gap-2">
                                <div class="font-semibold text-sm flex items-center gap-1">
                                    <i data-lucide="calendar-plus" class="w-4 h-4"></i> Đề xuất đặt sân
                                </div>
                                <div class="text-sm">
                                    <div x-text="msg.proposal.fieldName"></div>
                                    <div class="opacity-70 text-xs">
                                        <span x-text="msg.proposal.date"></span> ·
                                        <span x-text="msg.proposal.startTime"></span>–<span x-text="msg.proposal.endTime"></span>
                                    </div>
                                    <div class="font-bold text-primary" x-text="formatVND(msg.proposal.totalPrice)"></div>
                                </div>
                                <button class="btn btn-primary btn-sm" :disabled="msg.proposalDone"
                                        @click="confirmBooking(msg)">
                                    <span x-show="!msg.proposalDone">Xác nhận đặt</span>
                                    <span x-show="msg.proposalDone">Đã xử lý</span>
                                </button>
                                <div class="text-xs opacity-60">Lịch chỉ được tạo khi bạn bấm nút này.</div>
                            </div>
                        </div>
                    </template>
                </div>
            </template>
            <div x-show="loading" class="chat chat-start">
                <div class="chat-bubble"><span class="loading loading-dots loading-sm"></span></div>
            </div>
        </div>

        <%-- Câu hỏi gợi ý --%>
        <div class="px-3 pt-2 flex flex-wrap gap-1 bg-base-100">
            <template x-for="s in suggestions" :key="s">
                <button class="badge badge-outline badge-sm cursor-pointer py-2" @click="send(s)" x-text="s"></button>
            </template>
        </div>

        <form class="p-3 flex gap-2 bg-base-100" @submit.prevent="send(input)">
            <input type="text" x-model="input" maxlength="500"
                   class="input input-bordered flex-1" placeholder="Hỏi về sân, giá, lịch trống...">
            <button type="submit" class="btn btn-primary btn-square" :disabled="loading" aria-label="Gửi">
                <i data-lucide="send" class="w-5 h-5"></i>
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
