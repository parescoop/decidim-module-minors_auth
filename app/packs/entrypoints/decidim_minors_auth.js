// Images
require.context("../images", true)

$(document).ready(()=>{
    $("form.edit_minors_auth").keypress(function (event) {
        if (event.keyCode == 13) {
        }
    });

    function initKeyPress(inputSelector, modalSelector) {
        $(inputSelector).keypress(function (event) {
            if (event.keyCode == 13) {
                event.preventDefault();
                const link = event.currentTarget;
                const $modal = window.Decidim.currentDialogs[modalSelector];
                let $dialog = $($modal.dialog).find(`#${modalSelector}-content`)
                $.ajax({
                    type: "get",
                    url: link.dataset.minorsAuthOpenUrl,
                    data: { fiscal_code: event.currentTarget.value },
                    success: (html) => {
                        const $html = $(html);

                        $dialog.html($html);
                        $modal.open()
                    },
                    error: function (request, status, error) {
                        $dialog.html(`<h3>${status}</h3><p>${error}</p>`);
                    }
                });
                $modal.open()
            }
        });
    }


    initKeyPress("input#minors_auth_add_resident_cf", 'show-confirmation-cf_residenti')
    initKeyPress("input#minors_auth_add_city_user_cf", 'show-confirmation-cf_non_residenti')
    initKeyPress("input#minors_auth_search_authorization", 'show-confirmation-cf_offline')
});

// CSS
import "stylesheets/decidim/minors_auth/admin/application.scss"