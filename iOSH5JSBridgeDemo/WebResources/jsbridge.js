/**
 * JSBridge JavaScript Client Library
 * 统一 WKWebView 消息桥
 */

(function (window) {
    if (window.JSBridge) {
        return;
    }

    var JSBridge = {
        _callbacks: {},
        _callbackIdCounter: 1,

        /**
         * 调用 Native 功能
         * @param {string} action - 功能名称
         * @param {object} params - 参数对象
         * @param {function} callback - 回调函数 (response) => {}
         */
        call: function (action, params, callback) {
            if (typeof params === 'function') {
                callback = params;
                params = {};
            }
            params = params || {};

            var callbackId = null;
            if (typeof callback === 'function') {
                callbackId = 'cb_' + (this._callbackIdCounter++) + '_' + new Date().getTime();
                this._callbacks[callbackId] = callback;
            }

            var message = {
                action: action,
                params: params,
                callbackId: callbackId
            };

            // 判断环境并使用 window.webkit.messageHandlers 发送
            if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.JSBridge) {
                window.webkit.messageHandlers.JSBridge.postMessage(message);
            } else {
                console.warn('[JSBridge] window.webkit.messageHandlers.JSBridge 不可用, 当前环境:', message);
                if (callbackId) {
                    this.handleCallback(callbackId, {
                        code: 500,
                        message: 'Native JSBridge 环境未检测到，可能在普通浏览器中运行',
                        data: null
                    });
                }
            }
        },

        /**
         * Native 处理完成后调用的回调接口
         * @param {string} callbackId - 回调ID
         * @param {object} response - Native 返回的数据 JSON 对象 { code, message, data }
         */
        handleCallback: function (callbackId, response) {
            if (callbackId && this._callbacks[callbackId]) {
                try {
                    this._callbacks[callbackId](response);
                } catch (e) {
                    console.error('[JSBridge] 回调执行异常:', e);
                } finally {
                    delete this._callbacks[callbackId];
                }
            }
        }
    };

    window.JSBridge = JSBridge;
})(window);
