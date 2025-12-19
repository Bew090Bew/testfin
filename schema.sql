CREATE TABLE IF NOT EXISTS `user` (
  `user_id` int unsigned NOT NULL,
  `username` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','user1','user2') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('active','disabled') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT (now())
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table bb.user: ~1 rows (approximately)
REPLACE INTO `user` (`user_id`, `username`, `password`, `role`, `status`, `created_at`) VALUES
	(1, 'Bew', '1234', 'admin', 'active', '2025-12-18 07:31:42');
