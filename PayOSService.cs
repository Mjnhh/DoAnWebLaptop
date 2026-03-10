using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Web.Script.Serialization;

namespace WebBanLaptop
{
    public static class PayOSService
    {
        private const string ApiBase = "https://api-merchant.payos.vn";

        public static string CreatePaymentLink(int orderCode, long amount, string description, string returnUrl, string cancelUrl)
        {
            var clientId   = ConfigurationManager.AppSettings["PayOSClientId"];
            var apiKey     = ConfigurationManager.AppSettings["PayOSApiKey"];
            var checksumKey = ConfigurationManager.AppSettings["PayOSChecksumKey"];

            // description tối đa 25 ký tự
            if (description.Length > 25) description = description.Substring(0, 25);

            var signature = BuildSignature(amount, cancelUrl, description, orderCode, returnUrl, checksumKey);

            var body = new
            {
                orderCode  = orderCode,
                amount     = amount,
                description = description,
                returnUrl  = returnUrl,
                cancelUrl  = cancelUrl,
                signature  = signature
            };

            var json    = new JavaScriptSerializer().Serialize(body);
            var resJson = Post(ApiBase + "/v2/payment-requests", json, clientId, apiKey);
            var data    = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(resJson);

            if (data["code"].ToString() != "00")
                throw new Exception("PayOS error: " + data["desc"]);

            var dataObj = data["data"] as Dictionary<string, object>;
            return dataObj["checkoutUrl"].ToString();
        }

        // Gọi từ ReturnUrl - trả về (status, orderCode)
        public static (string status, int orderCode) GetPaymentStatus(int orderCode)
        {
            var clientId = ConfigurationManager.AppSettings["PayOSClientId"];
            var apiKey   = ConfigurationManager.AppSettings["PayOSApiKey"];

            var resJson = Get(ApiBase + "/v2/payment-requests/" + orderCode, clientId, apiKey);
            var data    = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(resJson);

            if (data["code"].ToString() != "00")
                return ("ERROR", 0);

            var dataObj = data["data"] as Dictionary<string, object>;
            var status  = dataObj["status"].ToString(); // PAID, CANCELLED, PENDING
            var code    = Convert.ToInt32(dataObj["orderCode"]);
            return (status, code);
        }

        // Verify checksum từ ReturnUrl params
        public static bool VerifyReturnUrl(
            string code, string id, string cancel, string status, string orderCode,
            string receivedSignature)
        {
            var checksumKey = ConfigurationManager.AppSettings["PayOSChecksumKey"];

            // Sort alphabetically: cancel, code, id, orderCode, status
            var raw = $"cancel={cancel}&code={code}&id={id}&orderCode={orderCode}&status={status}";
            var expected = HmacSHA256(checksumKey, raw);

            return string.Equals(expected, receivedSignature, StringComparison.OrdinalIgnoreCase);
        }

        private static string BuildSignature(long amount, string cancelUrl, string description, int orderCode, string returnUrl, string checksumKey)
        {
            var raw = $"amount={amount}&cancelUrl={cancelUrl}&description={description}&orderCode={orderCode}&returnUrl={returnUrl}";
            return HmacSHA256(checksumKey, raw);
        }

        private static string HmacSHA256(string key, string data)
        {
            using (var hmac = new HMACSHA256(Encoding.UTF8.GetBytes(key)))
            {
                var hash = hmac.ComputeHash(Encoding.UTF8.GetBytes(data));
                return BitConverter.ToString(hash).Replace("-", "").ToLowerInvariant();
            }
        }

        private static string Post(string url, string json, string clientId, string apiKey)
        {
            var req = (HttpWebRequest)WebRequest.Create(url);
            req.Method      = "POST";
            req.ContentType = "application/json";
            req.Headers.Add("x-client-id", clientId);
            req.Headers.Add("x-api-key", apiKey);

            var bytes = Encoding.UTF8.GetBytes(json);
            req.ContentLength = bytes.Length;
            using (var s = req.GetRequestStream()) s.Write(bytes, 0, bytes.Length);

            try
            {
                using (var res = (HttpWebResponse)req.GetResponse())
                using (var sr = new StreamReader(res.GetResponseStream(), Encoding.UTF8))
                    return sr.ReadToEnd();
            }
            catch (WebException ex) when (ex.Response != null)
            {
                using (var sr = new StreamReader(ex.Response.GetResponseStream(), Encoding.UTF8))
                    return sr.ReadToEnd();
            }
        }

        private static string Get(string url, string clientId, string apiKey)
        {
            var req = (HttpWebRequest)WebRequest.Create(url);
            req.Method = "GET";
            req.Headers.Add("x-client-id", clientId);
            req.Headers.Add("x-api-key", apiKey);

            using (var res = (HttpWebResponse)req.GetResponse())
            using (var sr = new StreamReader(res.GetResponseStream(), Encoding.UTF8))
                return sr.ReadToEnd();
        }
    }
}
