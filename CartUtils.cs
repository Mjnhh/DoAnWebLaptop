using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;

namespace WebBanLaptop
{
    [Serializable]
    public class CartItem
    {
        public int ProductId { get; set; }
        public string ProductName { get; set; }
        public decimal UnitPrice { get; set; }
        public int Quantity { get; set; }

        public decimal SubTotal
        {
            get { return UnitPrice * Quantity; }
        }
    }

    public static class CartUtils
    {
        public const string CartSessionKey = "CART";

        public static List<CartItem> GetCart(HttpSessionState session)
        {
            if (session == null) return new List<CartItem>();

            var cart = session[CartSessionKey] as List<CartItem>;
            if (cart == null)
            {
                cart = new List<CartItem>();
                session[CartSessionKey] = cart;
            }

            return cart;
        }

        public static int GetTotalQuantity(HttpSessionState session)
        {
            return GetCart(session).Sum(x => x.Quantity);
        }

        public static decimal GetTotalAmount(HttpSessionState session)
        {
            return GetCart(session).Sum(x => x.SubTotal);
        }

        public static void AddToCart(HttpSessionState session, int productId, string productName, decimal unitPrice, int quantity)
        {
            if (quantity <= 0) quantity = 1;

            var cart = GetCart(session);
            var existing = cart.FirstOrDefault(x => x.ProductId == productId);
            if (existing != null)
            {
                existing.Quantity += quantity;
                return;
            }

            cart.Add(new CartItem
            {
                ProductId = productId,
                ProductName = productName,
                UnitPrice = unitPrice,
                Quantity = quantity
            });
        }

        public static void UpdateQuantity(HttpSessionState session, int productId, int quantity)
        {
            var cart = GetCart(session);
            var existing = cart.FirstOrDefault(x => x.ProductId == productId);
            if (existing == null) return;

            if (quantity <= 0)
            {
                cart.Remove(existing);
                return;
            }

            existing.Quantity = quantity;
        }

        public static void RemoveFromCart(HttpSessionState session, int productId)
        {
            var cart = GetCart(session);
            var existing = cart.FirstOrDefault(x => x.ProductId == productId);
            if (existing == null) return;

            cart.Remove(existing);
        }

        public static void ClearCart(HttpSessionState session)
        {
            if (session == null) return;
            session.Remove(CartSessionKey);
        }
    }
}
