// Mobile sidebar toggle
const sidebar = document.getElementById('sidebar');
const backdrop = document.getElementById('sidebar-backdrop');
const toggle = document.getElementById('sidebar-toggle');

function setSidebar(open) {
    sidebar?.classList.toggle('-translate-x-full', !open);
    backdrop?.classList.toggle('hidden', !open);
}

toggle?.addEventListener('click', () => setSidebar(true));
backdrop?.addEventListener('click', () => setSidebar(false));

// "Lain-lain" option: <select data-other-select="field-id"> reveals the
// free-text field while the "other" option is selected.
const OTHER_VALUE = '__lainnya__';
document.querySelectorAll('select[data-other-select]').forEach((select) => {
    const field = document.getElementById(select.dataset.otherSelect);
    const input = field?.querySelector('input');
    const sync = () => {
        const isOther = select.value === OTHER_VALUE;
        field?.classList.toggle('hidden', !isOther);
        if (input) {
            input.required = isOther;
            if (isOther && document.activeElement === select) input.focus();
        }
    };
    select.addEventListener('change', sync);
    sync();
});

// Confirmation for destructive forms: <form data-confirm="Pesan konfirmasi">
document.addEventListener('submit', (event) => {
    const message = event.target.dataset?.confirm;
    if (message && !window.confirm(message)) {
        event.preventDefault();
    }
});
