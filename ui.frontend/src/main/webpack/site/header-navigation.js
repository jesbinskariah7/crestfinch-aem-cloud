(function () {
    "use strict";

    function initHeaderNavigation() {
        const breakpoint = window.matchMedia("(max-width: 63.9375rem)");

        document.querySelectorAll(
            "header.experiencefragment .navigation"
        ).forEach((wrapper, index) => {
            const nav = wrapper.querySelector(".cmp-navigation");

            if (!nav || !nav.querySelector("a") ||
                wrapper.classList.contains("is-menu-enhanced")) {
                return;
            }

            const button = document.createElement("button");

            nav.id = nav.id || `crestfinch-navigation-${index}`;

            button.type = "button";
            button.className = "header-menu-toggle";
            button.setAttribute("aria-label", "Main menu");
            button.setAttribute("aria-controls", nav.id);

            function setExpanded(expanded) {
                button.setAttribute("aria-expanded", String(expanded));
                nav.hidden = breakpoint.matches && !expanded;
            }

            function updateLayout() {
                if (!breakpoint.matches && document.activeElement === button) {
                    nav.hidden = false;
                    nav.querySelector("a").focus();
                }
                setExpanded(!breakpoint.matches);
            }

            button.addEventListener("click", () => {
                setExpanded(button.getAttribute("aria-expanded") !== "true");
            });

            wrapper.addEventListener("keydown", (event) => {
                if (event.key === "Escape" && breakpoint.matches &&
                    button.getAttribute("aria-expanded") === "true") {
                    setExpanded(false);
                    button.focus();
                }
            });

            wrapper.insertBefore(button, nav);
            wrapper.classList.add("is-menu-enhanced");

            breakpoint.addEventListener("change", updateLayout);
            updateLayout();
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", initHeaderNavigation);
    } else {
        initHeaderNavigation();
    }
})();