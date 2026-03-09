using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Text;

namespace WebBanLaptop
{
    public static class VNPayService
    {
        public static string CreatePaymentUrl(int orderId, decimal amount, string orderInfo, string ipAddress)
        {
            var vnpUrl     = ConfigurationManager.AppSettings["VNPayUrl"];
            var tmnCode    = ConfigurationManager.AppSettings["VNPayTmnCode"];
            var hashSecret = ConfigurationManager.AppSettings["VNPayHashSecret"];
            var returnUrl  = ConfigurationManager.AppSettings["VNPayReturnUrl"];

            if (string.IsNullOrWhiteSpace(tmnCode) || string.IsNullOrWhiteSpace(hashSecret))
                throw new InvalidOperationException("VNPay chua duoc cau hinh.");

            var vnNow = GetVietnamTime();

            // SortedDictionary -> keys sorted alphabetically (requirement of VNPay)
            var vnpParams = new SortedDictionary<string, string>
            {
                { "vnp_Version",    "2.1.0"                              },
                { "vnp_Command",    "pay"                                 },
                { "vnp_TmnCode",    tmnCode                               },
                { "vnp_Amount",     ((long)(amount * 100)).ToString()     },
                { "vnp_CurrCode",   "VND"                                 },
                { "vnp_TxnRef",     orderId.ToString()                    },
                { "vnp_OrderInfo",  orderInfo                             },
                { "vnp_OrderType",  "other"                               },
                { "vnp_Locale",     "vn"                                  },
                { "vnp_ReturnUrl",  returnUrl                             },
                { "vnp_IpAddr",     ipAddress ?? "127.0.0.1"              },
                { "vnp_CreateDate", vnNow.ToString("yyyyMMddHHmmss")      },
                { "vnp_ExpireDate", vnNow.AddMinutes(15).ToString("yyyyMMddHHmmss") }
            };

            // --- Build hash data: key=value (NOT URL-encoded)
            //     joined by & without trailing &  (mirrors VnPayLibrary official sample)
            var hashBuilder = new StringBuilder();
            foreach (var kv in vnpParams)
            {
                if (!string.IsNullOrEmpty(kv.Value))
                {
                    if (hashBuilder.Length > 0) hashBuilder.Append('&');
                    hashBuilder.Append(kv.Key);
                    hashBuilder.Append('=');
                    hashBuilder.Append(kv.Value);
                }
            }

            var secureHash = HmacSHA512(hashSecret, hashBuilder.ToString());

            // --- Build query string for URL (encode for URL transmission)
            var queryBuilder = new StringBuilder();
            foreach (var kv in vnpParams)
            {
                if (!string.IsNullOrEmpty(kv.Value))
                {
                    if (queryBuilder.Length > 0) queryBuilder.Append('&');
                    queryBuilder.Append(WebUtility.UrlEncode(kv.Key));
                    queryBuilder.Append('=');
                    queryBuilder.Append(WebUtility.UrlEncode(kv.Value));
                }
            }
            queryBuilder.Append("&vnp_SecureHash=");
            queryBuilder.Append(secureHash);

            return vnpUrl + "?" + queryBuilder;
        }

        public static bool ValidateCallback(
            System.Collections.Specialized.NameValueCollection queryParams,
            out int orderId,
            out string responseCode)
        {
            orderId      = 0;
            responseCode = "";

            var hashSecret = ConfigurationManager.AppSettings["VNPayHashSecret"];
            if (string.IsNullOrWhiteSpace(hashSecret)) return false;

            var vnpSecureHash = queryParams["vnp_SecureHash"];
            if (string.IsNullOrWhiteSpace(vnpSecureHash)) return false;

            // Collect & sort all vnp_ params except SecureHash / SecureHashType
            var signParams = new SortedDictionary<string, string>();
            foreach (string key in queryParams.AllKeys)
            {
                if (!string.IsNullOrEmpty(key)
                    && key.StartsWith("vnp_")
                    && !key.Equals("vnp_SecureHash",     StringComparison.OrdinalIgnoreCase)
                    && !key.Equals("vnp_SecureHashType", StringComparison.OrdinalIgnoreCase))
                {
                    var val = queryParams[key];
                    if (!string.IsNullOrEmpty(val))
                        signParams[key] = val;
                }
            }

            // Rebuild hash data the same way VNPay builds it:
            // key=value (NOT URL-encoded) joined by &
            var hashBuilder = new StringBuilder();
            foreach (var kv in signParams)
            {
                if (hashBuilder.Length > 0) hashBuilder.Append('&');
                hashBuilder.Append(kv.Key);
                hashBuilder.Append('=');
                hashBuilder.Append(kv.Value);
            }

            var computedHash = HmacSHA512(hashSecret, hashBuilder.ToString());

            if (!string.Equals(computedHash, vnpSecureHash, StringComparison.OrdinalIgnoreCase))
                return false;

            responseCode = queryParams["vnp_ResponseCode"] ?? "";
            int.TryParse(queryParams["vnp_TxnRef"], out orderId);
            return true;
        }

        // Vietnam Standard Time (UTC+7) – required by VNPay for vnp_CreateDate / vnp_ExpireDate
        private static DateTime GetVietnamTime()
        {
            try
            {
                var tz = TimeZoneInfo.FindSystemTimeZoneById("SE Asia Standard Time");
                return TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, tz);
            }
            catch
            {
                return DateTime.UtcNow.AddHours(7);
            }
        }

        private static string HmacSHA512(string key, string data)
        {
            using (var hmac = new HMACSHA512(Encoding.UTF8.GetBytes(key)))
            {
                var hash = hmac.ComputeHash(Encoding.UTF8.GetBytes(data));
                return BitConverter.ToString(hash).Replace("-", "").ToLowerInvariant();
            }
        }
    }
}
