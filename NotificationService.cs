using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

namespace WebBanLaptop
{
    public class NotificationService
    {
        public class Notification
        {
            public string Title { get; set; }
            public string Message { get; set; }
            public DateTime CreatedAt { get; set; }
            public bool IsRead { get; set; }
        }

        private static string GetConnectionString()
        {
            return ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"].ConnectionString;
        }

        public static void AddNotification(int userId, string title, string message)
        {
            if (userId <= 0) return;
            var cs = GetConnectionString();
            const string sql = @"INSERT INTO Notifications(UserId, Title, Message, CreatedAt, IsRead)
                                 VALUES (@UserId, @Title, @Message, GETDATE(), 0)";

            using (var conn = new SqlConnection(cs))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                cmd.Parameters.AddWithValue("@Title", (object)(title ?? "Thông báo"));
                cmd.Parameters.AddWithValue("@Message", (object)(message ?? string.Empty));

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public static IList<Notification> GetNotifications(int userId, bool markAsRead = true)
        {
            if (userId <= 0) return new List<Notification>();
            var cs = GetConnectionString();
            var list = new List<Notification>();

            const string sql = @"SELECT TOP 20 Title, Message, CreatedAt, IsRead
                                  FROM Notifications
                                  WHERE UserId = @UserId
                                  ORDER BY CreatedAt DESC";

            using (var conn = new SqlConnection(cs))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        list.Add(new Notification
                        {
                            Title = Convert.ToString(reader["Title"] ?? "Thông báo"),
                            Message = Convert.ToString(reader["Message"] ?? string.Empty),
                            CreatedAt = Convert.ToDateTime(reader["CreatedAt"] ?? DateTime.Now),
                            IsRead = Convert.ToBoolean(reader["IsRead"] ?? false)
                        });
                    }
                }
            }

            if (markAsRead && list.Any(n => !n.IsRead))
            {
                MarkAllRead(userId);
                foreach (var n in list) n.IsRead = true;
            }

            return list;
        }

        public static int GetUnreadCount(int userId)
        {
            if (userId <= 0) return 0;
            var cs = GetConnectionString();
            const string sql = "SELECT COUNT(1) FROM Notifications WHERE UserId = @UserId AND IsRead = 0";
            using (var conn = new SqlConnection(cs))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                var result = cmd.ExecuteScalar();
                int count;
                if (result != null && int.TryParse(Convert.ToString(result), out count)) return count;
                return 0;
            }
        }

        public static void MarkAllRead(int userId)
        {
            if (userId <= 0) return;
            var cs = GetConnectionString();
            const string sql = "UPDATE Notifications SET IsRead = 1 WHERE UserId = @UserId AND IsRead = 0";
            using (var conn = new SqlConnection(cs))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }
}
