// ابزارهای کوچک برنامه که بعد از رندر Blazor هم باید کار کنند.
window.offsetApp = window.offsetApp || {
    refreshIcons: function () {
        if (window.lucide && typeof window.lucide.createIcons === "function") {
            window.lucide.createIcons();
        }
    },
    printPage: function () {
        window.print();
    }
};
