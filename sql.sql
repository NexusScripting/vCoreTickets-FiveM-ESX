CREATE TABLE IF NOT EXISTS `tickets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `sender_name` varchar(100) NOT NULL,
  `title` varchar(100) NOT NULL,
  `reason` text NOT NULL,
  `status` varchar(20) DEFAULT 'open',
  `admin_claimed` varchar(60) DEFAULT NULL,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);