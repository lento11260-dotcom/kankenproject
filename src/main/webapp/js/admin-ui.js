// admin-ui.js: toast, modal, and AJAX helpers
(function(window){
    const adminUI = {};

    // --- Toast ---
    function createToast(type, message) {
        const containerId = 'admin-toast-container';
        let container = document.getElementById(containerId);
        if (!container) {
            container = document.createElement('div');
            container.id = containerId;
            container.className = 'toast-container';
            document.body.appendChild(container);
        }

        const toast = document.createElement('div');
        toast.className = 'toast ' + (type || 'info');
        toast.innerHTML = `<span class="icon">${type === 'success' ? '✔' : type === 'error' ? '✖' : 'ℹ'}</span><div class="message">${message}</div>`;
        container.appendChild(toast);

        setTimeout(() => {
            toast.style.opacity = '0';
            setTimeout(() => container.removeChild(toast), 400);
        }, 3500);
    }

    adminUI.showToast = function(type, message) {
        createToast(type, message);
    };

    // --- Modal ---
    function ensureModal() {
        let overlay = document.getElementById('admin-modal-overlay');
        if (!overlay) {
            overlay = document.createElement('div');
            overlay.id = 'admin-modal-overlay';
            overlay.className = 'modal-overlay';
            overlay.innerHTML = `
                <div class="modal-dialog">
                    <div class="modal-header" id="admin-modal-title"></div>
                    <div class="modal-body" id="admin-modal-body"></div>
                    <div class="modal-actions">
                        <button id="admin-modal-cancel" class="btn btn-admin small">Cancel</button>
                        <button id="admin-modal-ok" class="btn btn-admin primary small">OK</button>
                    </div>
                </div>
            `;
            document.body.appendChild(overlay);
        }
        return overlay;
    }

    adminUI.showConfirm = function(title, message, onConfirm) {
        const overlay = ensureModal();
        document.getElementById('admin-modal-title').textContent = title || 'Confirm';
        document.getElementById('admin-modal-body').textContent = message || '';
        overlay.classList.add('visible');

        const ok = document.getElementById('admin-modal-ok');
        const cancel = document.getElementById('admin-modal-cancel');

        function cleanup() {
            overlay.classList.remove('visible');
            ok.removeEventListener('click', onOk);
            cancel.removeEventListener('click', onCancel);
        }
        function onOk() { cleanup(); if (typeof onConfirm === 'function') onConfirm(true); }
        function onCancel() { cleanup(); if (typeof onConfirm === 'function') onConfirm(false); }

        ok.addEventListener('click', onOk);
        cancel.addEventListener('click', onCancel);
    };

    // --- AJAX helpers ---
    function postJSON(url, data, cb) {
        const xhr = new XMLHttpRequest();
        xhr.open('POST', url, true);
        xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
        xhr.onreadystatechange = function() {
            if (xhr.readyState === 4) {
                let json = null;
                try { json = JSON.parse(xhr.responseText); } catch(e) { json = null; }
                cb && cb(xhr.status, json);
            }
        };
        const params = Object.keys(data || {}).map(k => encodeURIComponent(k) + '=' + encodeURIComponent(data[k])).join('&');
        xhr.send(params);
    }

    adminUI.updateUserRole = function(contextPath, userId, isAdmin, onDone) {
        const url = contextPath + '/admin/update-role';
        postJSON(url, { userId: userId, isAdmin: isAdmin ? 'Y' : 'N' }, function(status, json){
            if (status === 200 && json && json.success) {
                adminUI.showToast('success', '権限を更新しました');
                onDone && onDone(true, json);
            } else {
                adminUI.showToast('error', '更新に失敗しました');
                onDone && onDone(false, json);
            }
        });
    };

    adminUI.deletePost = function(contextPath, postId, onDone) {
        const url = contextPath + '/admin/delete-post';
        postJSON(url, { postId: postId }, function(status, json){
            if (status === 200 && json && json.success) {
                adminUI.showToast('success', '投稿を削除しました');
                onDone && onDone(true, json);
            } else {
                adminUI.showToast('error', '削除に失敗しました');
                onDone && onDone(false, json);
            }
        });
    };

    // --- User status / delete helpers ---
    adminUI.updateUserStatus = function(contextPath, userId, isActive, onDone) {
        const url = contextPath + '/admin/update-status';
        postJSON(url, { userId: userId, isActive: isActive ? 'true' : 'false' }, function(status, json){
            if (status === 200 && json && json.success) {
                adminUI.showToast('success', isActive ? 'ユーザーを有効化しました' : 'ユーザーを無効化しました');
                onDone && onDone(true, json);
            } else {
                adminUI.showToast('error', '更新に失敗しました');
                onDone && onDone(false, json);
            }
        });
    };

    adminUI.deleteUser = function(contextPath, userId, onDone) {
        const url = contextPath + '/admin/delete-user';
        postJSON(url, { userId: userId }, function(status, json){
            if (status === 200 && json && json.success) {
                adminUI.showToast('success', 'ユーザーを削除しました');
                onDone && onDone(true, json);
            } else {
                adminUI.showToast('error', '削除に失敗しました');
                onDone && onDone(false, json);
            }
        });
    };

    // expose
    window.adminUI = adminUI;
})(window);