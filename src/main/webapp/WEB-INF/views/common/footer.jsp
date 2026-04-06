</footer>
<script>
// Validation utilities
function validateFutureDate(inputId, errorId) {
    const input = document.getElementById(inputId);
    const error = document.getElementById(errorId);
    if (!input || !error) return true;
    const val = new Date(input.value);
    const now = new Date();
    if (val <= now) {
        error.textContent = '❌ Ngày giờ phải trong tương lai!';
        error.style.display = 'block';
        input.style.borderColor = '#EF5350';
        return false;
    }
    error.style.display = 'none';
    input.style.borderColor = '';
    return true;
}

// Set min datetime to now
function setMinDatetime(inputId) {
    const el = document.getElementById(inputId);
    if (!el) return;
    const now = new Date();
    now.setMinutes(now.getMinutes() + 30);
    const yyyy = now.getFullYear();
    const mm = String(now.getMonth()+1).padStart(2,'0');
    const dd = String(now.getDate()).padStart(2,'0');
    const hh = String(now.getHours()).padStart(2,'0');
    const mi = String(now.getMinutes()).padStart(2,'0');
    el.min = `${yyyy}-${mm}-${dd}T${hh}:${mi}`;
}

// Number format
function formatCurrency(n) {
    return new Intl.NumberFormat('vi-VN',{style:'currency',currency:'VND'}).format(n);
}

// Confirm dialog
function confirmAction(msg, form) {
    if (confirm(msg)) form.submit();
    return false;
}
</script>
</body>
</html>
