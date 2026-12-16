package com.example.studysprint

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import org.json.JSONObject

/**
 * In-app Razorpay Test Mode Checkout Activity using Android WebView
 * so mobile APK launches Razorpay's real checkout UI cleanly.
 */
class RazorpayCheckoutActivity : Activity() {
    companion object {
        const val EXTRA_KEY_ID = "keyId"
        const val EXTRA_ORDER_ID = "orderId"
        const val EXTRA_AMOUNT_PAISE = "amountPaise"
        const val EXTRA_DESCRIPTION = "description"
        const val RESULT_PAYMENT_ID = "paymentId"
        const val RESULT_SIGNATURE = "signature"
        const val RESULT_ERROR = "error"
        const val RESULT_CANCELLED = "cancelled"
    }

    private lateinit var webView: WebView
    private var completed = false

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val keyId = intent.getStringExtra(EXTRA_KEY_ID) ?: ""
        val orderId = intent.getStringExtra(EXTRA_ORDER_ID) ?: ""
        val amountPaise = intent.getIntExtra(EXTRA_AMOUNT_PAISE, 10000)
        val description = intent.getStringExtra(EXTRA_DESCRIPTION) ?: "StudySprint"

        webView = WebView(this).apply {
            setBackgroundColor(Color.parseColor("#050505"))
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.javaScriptCanOpenWindowsAutomatically = true
            settings.setSupportMultipleWindows(false)
            webChromeClient = WebChromeClient()
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(
                    view: WebView?,
                    request: WebResourceRequest?,
                ): Boolean {
                    val uri = request?.url ?: return false
                    val scheme = uri.scheme?.lowercase() ?: ""
                    if (scheme != "http" && scheme != "https" && scheme != "about") {
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, uri))
                        } catch (_: Throwable) {
                        }
                        return true
                    }
                    return false
                }
            }
            addJavascriptInterface(CheckoutBridge(), "StudySprintPay")
        }
        setContentView(webView)

        val optionsJson = JSONObject().apply {
            put("key", keyId)
            put("amount", amountPaise)
            put("currency", "INR")
            put("name", "StudySprint")
            put("description", description)
            put("order_id", orderId)
            put("theme", JSONObject().put("color", "#83D65C"))
        }.toString()

        val html = """
            <!DOCTYPE html>
            <html>
            <head>
              <meta charset="utf-8">
              <meta name="viewport" content="width=device-width, initial-scale=1.0">
              <title>Razorpay Checkout</title>
              <style>
                body {
                  margin: 0;
                  min-height: 100vh;
                  display: flex;
                  flex-direction: column;
                  align-items: center;
                  justify-content: center;
                  background: #050505;
                  color: #FCFFFA;
                  font-family: sans-serif;
                  text-align: center;
                  padding: 24px;
                }
                .pill { color: #83D65C; font-weight: 700; margin-top: 8px; }
                button {
                  margin-top: 18px;
                  padding: 12px 20px;
                  border-radius: 999px;
                  border: 1px solid #335B22;
                  background: #171817;
                  color: #FCFFFA;
                  font-weight: 700;
                }
              </style>
              <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
            </head>
            <body>
              <div>Opening Razorpay Checkout...</div>
              <div class="pill">StudySprint Test Mode</div>
              <button onclick="StudySprintPay.onDismiss()">Cancel</button>
              <script>
                (function() {
                  try {
                    if (typeof Razorpay === 'undefined') {
                      StudySprintPay.onError('Could not load Razorpay checkout script.');
                      return;
                    }
                    var opts = $optionsJson;
                    opts.handler = function(resp) {
                      StudySprintPay.onSuccess(
                        resp.razorpay_payment_id || '',
                        resp.razorpay_signature || ''
                      );
                    };
                    opts.modal = {
                      ondismiss: function() {
                        StudySprintPay.onDismiss();
                      }
                    };
                    var rzp = new Razorpay(opts);
                    rzp.on('payment.failed', function(resp) {
                      var msg = (resp && resp.error && resp.error.description) || 'Payment failed';
                      StudySprintPay.onError(msg);
                    });
                    rzp.open();
                  } catch (e) {
                    StudySprintPay.onError(String(e));
                  }
                })();
              </script>
            </body>
            </html>
        """.trimIndent()

        webView.loadDataWithBaseURL(
            "https://studysprint.developermeetratwani.workers.dev",
            html,
            "text/html",
            "utf-8",
            null,
        )
    }

    override fun onBackPressed() {
        if (!completed) {
            setResult(
                RESULT_CANCELED,
                Intent().putExtra(RESULT_CANCELLED, true),
            )
        }
        super.onBackPressed()
    }

    override fun onDestroy() {
        webView.destroy()
        super.onDestroy()
    }

    inner class CheckoutBridge {
        @JavascriptInterface
        fun onSuccess(paymentId: String, signature: String) {
            runOnUiThread {
                if (completed) return@runOnUiThread
                completed = true
                setResult(
                    RESULT_OK,
                    Intent()
                        .putExtra(RESULT_PAYMENT_ID, paymentId)
                        .putExtra(RESULT_SIGNATURE, signature),
                )
                finish()
            }
        }

        @JavascriptInterface
        fun onDismiss() {
            runOnUiThread {
                if (completed) return@runOnUiThread
                completed = true
                setResult(
                    RESULT_CANCELED,
                    Intent().putExtra(RESULT_CANCELLED, true),
                )
                finish()
            }
        }

        @JavascriptInterface
        fun onError(message: String) {
            runOnUiThread {
                if (completed) return@runOnUiThread
                completed = true
                setResult(
                    RESULT_CANCELED,
                    Intent().putExtra(RESULT_ERROR, message),
                )
                finish()
            }
        }
    }
}
