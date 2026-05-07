-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 07, 2026 at 10:18 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `protoarkdb`
--

-- --------------------------------------------------------

--
-- Table structure for table `artifacttable`
--

CREATE TABLE `artifacttable` (
  `ArtifactID` int(11) NOT NULL,
  `Name` varchar(100) NOT NULL,
  `MainStat` varchar(100) NOT NULL,
  `SubStat1` varchar(100) DEFAULT NULL,
  `SubStat2` varchar(100) DEFAULT NULL,
  `SubStat3` varchar(100) DEFAULT NULL,
  `SubStat4` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `artifacttable`
--

INSERT INTO `artifacttable` (`ArtifactID`, `Name`, `MainStat`, `SubStat1`, `SubStat2`, `SubStat3`, `SubStat4`) VALUES
(1, 'Gladiator Flower', 'HP', 'ATK%', 'Crit Rate', 'ATK%', 'DEF%'),
(2, 'Wanderer Feather', 'ATK', 'Crit DMG', 'Energy Recharge', 'DEF%', 'Crit Rate'),
(3, 'Gladiator Flower', 'HP', 'ATK%', 'Crit Rate', 'ATK%', 'DEF%'),
(4, 'Wanderer Feather', 'ATK', 'Crit DMG', 'Energy Recharge', 'DEF%', 'Crit Rate');

-- --------------------------------------------------------

--
-- Table structure for table `charactertable`
--

CREATE TABLE `charactertable` (
  `CharacterID` int(11) NOT NULL,
  `Name` varchar(100) NOT NULL,
  `Element` varchar(50) DEFAULT NULL,
  `Region` varchar(100) DEFAULT NULL,
  `Level` int(11) NOT NULL,
  `WeaponID` int(11) DEFAULT NULL,
  `Artifact1` int(11) DEFAULT NULL,
  `Artifact2` int(11) DEFAULT NULL,
  `Artifact3` int(11) DEFAULT NULL,
  `Artifact4` int(11) DEFAULT NULL,
  `AscensionMaterial` varchar(100) DEFAULT NULL
) ;

--
-- Dumping data for table `charactertable`
--

INSERT INTO `charactertable` (`CharacterID`, `Name`, `Element`, `Region`, `Level`, `WeaponID`, `Artifact1`, `Artifact2`, `Artifact3`, `Artifact4`, `AscensionMaterial`) VALUES
(6, 'Qiqi', 'cryo', 'liyue', 90, 1, 1, 2, 3, 4, 'raw cod'),
(9, 'test', 'pyro', 'liyue', 90, 1, 1, 2, 3, 4, 'banana'),
(11, 'lumine', 'geo', 'unknown', 90, 2, 1, 2, 3, 4, 'primogems');

--
-- Triggers `charactertable`
--
DELIMITER $$
CREATE TRIGGER `trg_validate_character_level` BEFORE INSERT ON `charactertable` FOR EACH ROW BEGIN
    IF NEW.Level < 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Character level must be greater than 0';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `domaintable`
--

CREATE TABLE `domaintable` (
  `DomainID` int(11) NOT NULL,
  `Name` varchar(100) NOT NULL,
  `Region` varchar(100) DEFAULT NULL,
  `Difficulty` enum('Easy','Medium','Hard','Extreme') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `domaintable`
--

INSERT INTO `domaintable` (`DomainID`, `Name`, `Region`, `Difficulty`) VALUES
(1, 'Storm Terror Lair', 'Mondstadt', 'Medium'),
(4, 'test', 'test', 'Easy'),
(5, 'malevolent shrine', 'shibuya', 'Hard'),
(6, 'blue house', 'pearl harbor', 'Easy');

--
-- Triggers `domaintable`
--
DELIMITER $$
CREATE TRIGGER `trg_delete_domain_mobs` AFTER DELETE ON `domaintable` FOR EACH ROW BEGIN
    DELETE FROM domain_mobs
    WHERE DomainID = OLD.DomainID;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `domain_mobs`
--

CREATE TABLE `domain_mobs` (
  `DomainMobID` int(11) NOT NULL,
  `DomainID` int(11) NOT NULL,
  `MobID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `domain_mobs`
--

INSERT INTO `domain_mobs` (`DomainMobID`, `DomainID`, `MobID`) VALUES
(1, 4, 1),
(2, 4, 2),
(3, 4, 3),
(4, 4, 4),
(5, 4, 5),
(6, 6, 1),
(7, 6, 2),
(8, 6, 3),
(9, 6, 4),
(10, 6, 5);

--
-- Triggers `domain_mobs`
--
DELIMITER $$
CREATE TRIGGER `trg_prevent_duplicate_domain_mob` BEFORE INSERT ON `domain_mobs` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM domain_mobs
        WHERE DomainID = NEW.DomainID
          AND MobID = NEW.MobID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Mob already exists in this domain';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `mobstable`
--

CREATE TABLE `mobstable` (
  `MobID` int(11) NOT NULL,
  `Name` varchar(100) NOT NULL,
  `Region` varchar(100) DEFAULT NULL,
  `Level` int(11) DEFAULT NULL,
  `Element` varchar(50) DEFAULT NULL,
  `HP` int(11) DEFAULT NULL,
  `ATK` int(11) DEFAULT NULL,
  `DEF` int(11) DEFAULT NULL,
  `CritRate` double DEFAULT NULL,
  `CritDmg` double DEFAULT NULL,
  `MobType` varchar(20) DEFAULT NULL
) ;

--
-- Dumping data for table `mobstable`
--

INSERT INTO `mobstable` (`MobID`, `Name`, `Region`, `Level`, `Element`, `HP`, `ATK`, `DEF`, `CritRate`, `CritDmg`, `MobType`) VALUES
(1, 'test', 'liyue', 20, '123', 0, 0, 0, 0, 0, 'Duelist'),
(2, 'test2', 'liyue', 90, '1000', 670, 123, 0, 100, 0, 'Duelist'),
(3, 'test3', 'liyue', 90, '123', 0, 0, 0, 0, 0, 'Duelist'),
(4, 'test4', 'liyue', 90, '123', 0, 0, 0, 0, 0, 'Duelist'),
(5, 'test5', 'liyue', 20, '0', 0, 0, 0, 0, 0, 'Duelist');

-- --------------------------------------------------------

--
-- Table structure for table `teamtable`
--

CREATE TABLE `teamtable` (
  `TeamID` int(11) NOT NULL,
  `Name` varchar(100) NOT NULL,
  `Char1` int(11) NOT NULL,
  `Char2` int(11) NOT NULL,
  `Char3` int(11) NOT NULL,
  `Char4` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `auth_provider` varchar(50) DEFAULT 'EMAIL',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `email`, `name`, `password`, `auth_provider`, `created_at`) VALUES
(1, 'test@example.com', 'Test User', 'ef92b778bafe771e89245b89ecbf08f8e6f9f3e7d4a2f8f8a6f6f3c7f5f5e8f8', 'EMAIL', '2026-04-26 19:06:24'),
(2, 'kevincalibo@gmail.com', 'kevin calibo', 'a81d3016d5abade93f60c0cd285b69573f79e81609cc7fdeac660258e5c0bd91', 'EMAIL', '2026-04-27 03:22:10'),
(3, 'aceassociation.007@gmail.com', 'Ondoy Kenji', 'a4aed9f86b4475e3788921ef00ae9f3c8f71ed6a671044d1659bd922c56eaa1a', 'EMAIL', '2026-04-27 03:23:34'),
(4, 'kylebaranggan997@gmail.com', 'kyle baranggan', '44e2d3d259c530a843d2662415439097adcd41ac9f6ad61432028534e972a6ff', 'EMAIL', '2026-04-30 10:25:55'),
(5, 'test', 'test', '37268335dd6931045bdcdf92623ff819a64244b53d0e746d438797349d4da578', 'EMAIL', '2026-04-30 10:26:33'),
(6, 'test1@gmail.com', 'test1', 'ecd71870d1963316a97e3ac3408c9835ad8cf0f3c1bc703527c30265534f75ae', 'EMAIL', '2026-04-30 10:53:57'),
(7, 'test@gmail.com', 'test2', '626aa60100e38a2b0a8c9b3512116bfb3ff9db5b986b21b27c2989e011629435', 'EMAIL', '2026-04-30 11:17:21');

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_character_weapon`
-- (See below for the actual view)
--
CREATE TABLE `vw_character_weapon` (
`CharacterID` int(11)
,`CharacterName` varchar(100)
,`Element` varchar(50)
,`Level` int(11)
,`WeaponName` varchar(100)
,`Attack` int(11)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_domain_mobs`
-- (See below for the actual view)
--
CREATE TABLE `vw_domain_mobs` (
`DomainID` int(11)
,`DomainName` varchar(100)
,`Difficulty` enum('Easy','Medium','Hard','Extreme')
,`MobName` varchar(100)
,`MobType` varchar(20)
,`HP` int(11)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_team_summary`
-- (See below for the actual view)
--
CREATE TABLE `vw_team_summary` (
`TeamID` int(11)
,`Name` varchar(100)
,`Char1` int(11)
,`Char2` int(11)
,`Char3` int(11)
,`Char4` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `weapontable`
--

CREATE TABLE `weapontable` (
  `WeaponID` int(11) NOT NULL,
  `Name` varchar(100) NOT NULL,
  `Type` varchar(50) NOT NULL,
  `Attack` int(11) NOT NULL,
  `SubStat` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `weapontable`
--

INSERT INTO `weapontable` (`WeaponID`, `Name`, `Type`, `Attack`, `SubStat`) VALUES
(1, 'Sword of Dawn', 'Sword', 120, 'Crit Rate'),
(2, 'Flame Bow', 'Bow', 150, 'ATK%'),
(3, 'spear of heaven', 'lance', 100, 'ATK%');

-- --------------------------------------------------------

--
-- Structure for view `vw_character_weapon`
--
DROP TABLE IF EXISTS `vw_character_weapon`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_character_weapon`  AS SELECT `c`.`CharacterID` AS `CharacterID`, `c`.`Name` AS `CharacterName`, `c`.`Element` AS `Element`, `c`.`Level` AS `Level`, `w`.`Name` AS `WeaponName`, `w`.`Attack` AS `Attack` FROM (`charactertable` `c` left join `weapontable` `w` on(`c`.`WeaponID` = `w`.`WeaponID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_domain_mobs`
--
DROP TABLE IF EXISTS `vw_domain_mobs`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_domain_mobs`  AS SELECT `d`.`DomainID` AS `DomainID`, `d`.`Name` AS `DomainName`, `d`.`Difficulty` AS `Difficulty`, `m`.`Name` AS `MobName`, `m`.`MobType` AS `MobType`, `m`.`HP` AS `HP` FROM ((`domaintable` `d` join `domain_mobs` `dm` on(`d`.`DomainID` = `dm`.`DomainID`)) join `mobstable` `m` on(`dm`.`MobID` = `m`.`MobID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_team_summary`
--
DROP TABLE IF EXISTS `vw_team_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_team_summary`  AS SELECT `teamtable`.`TeamID` AS `TeamID`, `teamtable`.`Name` AS `Name`, `teamtable`.`Char1` AS `Char1`, `teamtable`.`Char2` AS `Char2`, `teamtable`.`Char3` AS `Char3`, `teamtable`.`Char4` AS `Char4` FROM `teamtable` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `artifacttable`
--
ALTER TABLE `artifacttable`
  ADD PRIMARY KEY (`ArtifactID`);

--
-- Indexes for table `charactertable`
--
ALTER TABLE `charactertable`
  ADD PRIMARY KEY (`CharacterID`),
  ADD KEY `WeaponID` (`WeaponID`),
  ADD KEY `Artifact1` (`Artifact1`),
  ADD KEY `Artifact2` (`Artifact2`),
  ADD KEY `Artifact3` (`Artifact3`),
  ADD KEY `Artifact4` (`Artifact4`);

--
-- Indexes for table `domaintable`
--
ALTER TABLE `domaintable`
  ADD PRIMARY KEY (`DomainID`);

--
-- Indexes for table `domain_mobs`
--
ALTER TABLE `domain_mobs`
  ADD PRIMARY KEY (`DomainMobID`),
  ADD KEY `DomainID` (`DomainID`),
  ADD KEY `MobID` (`MobID`);

--
-- Indexes for table `mobstable`
--
ALTER TABLE `mobstable`
  ADD PRIMARY KEY (`MobID`);

--
-- Indexes for table `teamtable`
--
ALTER TABLE `teamtable`
  ADD PRIMARY KEY (`TeamID`),
  ADD KEY `Char1` (`Char1`),
  ADD KEY `Char2` (`Char2`),
  ADD KEY `Char3` (`Char3`),
  ADD KEY `Char4` (`Char4`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `weapontable`
--
ALTER TABLE `weapontable`
  ADD PRIMARY KEY (`WeaponID`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `artifacttable`
--
ALTER TABLE `artifacttable`
  MODIFY `ArtifactID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `charactertable`
--
ALTER TABLE `charactertable`
  MODIFY `CharacterID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `domaintable`
--
ALTER TABLE `domaintable`
  MODIFY `DomainID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `domain_mobs`
--
ALTER TABLE `domain_mobs`
  MODIFY `DomainMobID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `mobstable`
--
ALTER TABLE `mobstable`
  MODIFY `MobID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `teamtable`
--
ALTER TABLE `teamtable`
  MODIFY `TeamID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `weapontable`
--
ALTER TABLE `weapontable`
  MODIFY `WeaponID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `charactertable`
--
ALTER TABLE `charactertable`
  ADD CONSTRAINT `charactertable_ibfk_1` FOREIGN KEY (`WeaponID`) REFERENCES `weapontable` (`WeaponID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `charactertable_ibfk_2` FOREIGN KEY (`Artifact1`) REFERENCES `artifacttable` (`ArtifactID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `charactertable_ibfk_3` FOREIGN KEY (`Artifact2`) REFERENCES `artifacttable` (`ArtifactID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `charactertable_ibfk_4` FOREIGN KEY (`Artifact3`) REFERENCES `artifacttable` (`ArtifactID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `charactertable_ibfk_5` FOREIGN KEY (`Artifact4`) REFERENCES `artifacttable` (`ArtifactID`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `domain_mobs`
--
ALTER TABLE `domain_mobs`
  ADD CONSTRAINT `domain_mobs_ibfk_1` FOREIGN KEY (`DomainID`) REFERENCES `domaintable` (`DomainID`) ON DELETE CASCADE,
  ADD CONSTRAINT `domain_mobs_ibfk_2` FOREIGN KEY (`MobID`) REFERENCES `mobstable` (`MobID`) ON DELETE CASCADE;

--
-- Constraints for table `teamtable`
--
ALTER TABLE `teamtable`
  ADD CONSTRAINT `teamtable_ibfk_1` FOREIGN KEY (`Char1`) REFERENCES `charactertable` (`CharacterID`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `teamtable_ibfk_2` FOREIGN KEY (`Char2`) REFERENCES `charactertable` (`CharacterID`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `teamtable_ibfk_3` FOREIGN KEY (`Char3`) REFERENCES `charactertable` (`CharacterID`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `teamtable_ibfk_4` FOREIGN KEY (`Char4`) REFERENCES `charactertable` (`CharacterID`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
