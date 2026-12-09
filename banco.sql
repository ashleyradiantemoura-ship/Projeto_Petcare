-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 09/12/2026 às 02:37
-- Versão do servidor: 10.11.16-MariaDB
-- Versão do PHP: 8.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `petcare`
--
CREATE DATABASE petcare;
USE petcare;

-- --------------------------------------------------------

--
-- Estrutura para tabela `avisos`
--

CREATE TABLE `avisos` (
  `id_aviso` int(11) NOT NULL,
  `id_funcionario_criador` int(11) DEFAULT NULL,
  `titulo` varchar(150) NOT NULL,
  `mensagem` text NOT NULL,
  `tipo` enum('Informativo','Importante','Urgente') NOT NULL DEFAULT 'Informativo',
  `data_inicio` datetime DEFAULT NULL,
  `data_fim` datetime DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `data_criacao` timestamp NOT NULL DEFAULT current_timestamp(),
  `categoria` enum('sistema','pet','personalizado') NOT NULL DEFAULT 'sistema',
  `id_pet` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `avisos`
--

INSERT INTO `avisos` (`id_aviso`, `id_funcionario_criador`, `titulo`, `mensagem`, `tipo`, `data_inicio`, `data_fim`, `ativo`, `data_criacao`, `categoria`, `id_pet`) VALUES
(2, 10, 'Reposição de estoque vacina V8', 'Precisa de reposição no estoque', 'Urgente', '2026-10-14 00:16:57', NULL, 1, '2026-10-14 03:16:57', 'sistema', NULL),
(3, 10, 'Reunião em equipe', 'Reunião no dia de hoje com a equipe', 'Informativo', '2026-10-14 12:36:48', NULL, 1, '2026-10-14 15:36:48', 'sistema', NULL),
(4, 10, 'Consulta confirmada', 'Sua consulta do dia 29/10 está sendo confirmada', 'Informativo', '2026-10-28 21:11:01', NULL, 1, '2026-10-29 00:11:01', 'pet', 15),
(5, 10, 'Novo horário de funcionamento', 'Agora nosso horário de funcionamento aos domingos foram alterados', 'Importante', '2026-10-28 23:30:16', NULL, 1, '2026-10-29 02:30:16', 'sistema', NULL),
(6, 10, 'Vacinação Confirmada', 'A vacina V10 foi confirmada no dia 02/12 ás 14:30', 'Informativo', '2026-11-30 20:58:48', NULL, 1, '2026-11-30 23:58:48', 'pet', 36),
(7, 10, 'Exame confirmado', 'Exame confirmado', 'Urgente', '2026-12-01 12:22:51', NULL, 1, '2026-12-01 15:22:51', 'personalizado', NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `avisos_destinatarios`
--

CREATE TABLE `avisos_destinatarios` (
  `id_destinatario` int(11) NOT NULL,
  `id_aviso` int(11) NOT NULL,
  `tipo_destinatario` enum('funcionario','cliente') NOT NULL,
  `id_usuario` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `avisos_destinatarios`
--

INSERT INTO `avisos_destinatarios` (`id_destinatario`, `id_aviso`, `tipo_destinatario`, `id_usuario`) VALUES
(1, 4, 'cliente', 15),
(2, 5, 'funcionario', 7),
(3, 5, 'funcionario', 8),
(4, 5, 'funcionario', 9),
(5, 5, 'funcionario', 10),
(6, 5, 'funcionario', 11),
(7, 6, 'cliente', 15),
(8, 7, 'funcionario', 7),
(9, 7, 'funcionario', 8),
(10, 7, 'funcionario', 9),
(11, 7, 'funcionario', 10),
(12, 7, 'funcionario', 11);

-- --------------------------------------------------------

--
-- Estrutura para tabela `avisos_lidos`
--

CREATE TABLE `avisos_lidos` (
  `id_aviso_lido` int(11) NOT NULL,
  `id_aviso` int(11) NOT NULL,
  `id_funcionario` int(11) DEFAULT NULL,
  `id_cliente` int(11) DEFAULT NULL,
  `data_leitura` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `avisos_lidos`
--

INSERT INTO `avisos_lidos` (`id_aviso_lido`, `id_aviso`, `id_funcionario`, `id_cliente`, `data_leitura`) VALUES
(10, 3, 10, NULL, '2026-10-14 15:36:54'),
(11, 2, 10, NULL, '2026-10-14 15:36:54'),
(16, 4, NULL, 15, '2026-10-29 00:11:27'),
(18, 5, 10, NULL, '2026-10-29 02:30:32'),
(20, 6, NULL, 15, '2026-11-30 23:59:27');

-- --------------------------------------------------------

--
-- Estrutura para tabela `cargos`
--

CREATE TABLE `cargos` (
  `id_cargo` int(11) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `cargos`
--

INSERT INTO `cargos` (`id_cargo`, `nome`, `ativo`) VALUES
(1, 'Administrador', 1),
(2, 'Recepcionista/Atendente', 1),
(3, 'Médico/Veterinário', 1),
(4, 'Auxiliar Veterinário', 1);

-- --------------------------------------------------------

--
-- Estrutura para tabela `chamados_suporte`
--

CREATE TABLE `chamados_suporte` (
  `id_chamado` int(11) NOT NULL,
  `nome` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `assunto` varchar(180) NOT NULL,
  `mensagem` text NOT NULL,
  `ip` varchar(45) NOT NULL,
  `status_envio` enum('pendente','enviado','falha') NOT NULL DEFAULT 'pendente',
  `erro_envio` varchar(255) DEFAULT NULL,
  `data_criacao` timestamp NOT NULL DEFAULT current_timestamp(),
  `data_envio` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `chamados_suporte`
--

INSERT INTO `chamados_suporte` (`id_chamado`, `nome`, `email`, `assunto`, `mensagem`, `ip`, `status_envio`, `erro_envio`, `data_criacao`, `data_envio`) VALUES
(1, 'Ashley Radiante de Moura', 'ashley.radiantemoura@gmail.com', 'erro ao logar', 's fggrhytrutyju', '::1', 'enviado', NULL, '2026-11-30 19:21:38', '2026-11-30 16:21:41'),
(2, 'Ashley Radiante de Moura', 'ashley.radiantemoura@gmail.com', 'erro ao logar', 'SIstema não abre', '::1', 'enviado', NULL, '2026-11-30 23:47:20', '2026-11-30 20:47:24'),
(3, 'Ana Júlia', 'juhmontibeller@gmail.com', 'Erro ao tentar logar', 'asdfghjkl', '::1', 'enviado', NULL, '2026-12-01 10:47:30', '2026-12-01 07:47:36'),
(4, 'Ashley Radiante de Moura', 'ashley.radiantemoura@gmail.com', 'Erro ao tentar logar', 'ASDFGHJ', '::1', 'enviado', NULL, '2026-12-01 11:30:57', '2026-12-01 08:31:03'),
(5, 'Ashley Radiante de Moura', 'ashley.radiantemoura@gmail.com', 'Erro ao tentar logar', 'Erro', '::1', 'enviado', NULL, '2026-12-01 15:15:52', '2026-12-01 12:15:58');

-- --------------------------------------------------------

--
-- Estrutura para tabela `clientes`
--

CREATE TABLE `clientes` (
  `id_cliente` int(11) NOT NULL,
  `nome` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `cpf` varchar(11) NOT NULL,
  `data_nascimento` date NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `telefone` varchar(20) NOT NULL,
  `foto` varchar(255) DEFAULT NULL,
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `clientes`
--

INSERT INTO `clientes` (`id_cliente`, `nome`, `email`, `cpf`, `data_nascimento`, `senha_hash`, `telefone`, `foto`, `data_cadastro`) VALUES
(15, 'Ashley', 'ashley@gmail.com', '50385758897', '2006-01-18', '$2y$10$hVuzB2GxpbvML2htzvj90O2.irY/e6YWWCMnbqiTRQWs32LVfeXJe', '', '../imagens/perfis/perfil_cliente_15_d468a4ce253cf4ea.png', '2026-10-12 19:20:01'),
(16, 'Lucas', 'lucas@gmail.com', '13833315881', '1990-10-01', '$2y$10$80fMGPjTqmbatyjGzGo6Je8kEvy5VERimEOz/AsEKqxdgi1i3R9Zy', '', NULL, '2026-10-13 20:31:07'),
(20, 'Ana Paula', 'ana.paula@gmaiç.com', '', '0000-00-00', '', '', NULL, '2026-10-14 03:03:34'),
(28, 'Gabriella', 'gabriella@gmail.com', '71028463591', '1997-04-18', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', '(11) 98742-1635', NULL, '2026-10-14 03:09:58'),
(29, 'Vitória', 'vitoria@hotmail.com', '82645170392', '1999-08-23', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', '(11) 97631-8420', NULL, '2026-10-14 03:09:58'),
(30, 'Ana Júlia', 'anajulia@gmail.com', '63519284706', '2001-02-14', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', '(12) 99164-2753', NULL, '2026-10-14 03:09:58'),
(31, 'Keyla', 'keyla@hotmail.com', '49172683504', '1996-11-09', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', '(12) 98235-6147', NULL, '2026-10-14 03:09:58'),
(32, 'Bianca', 'bianca@gmail.com', '58304721695', '1998-06-27', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', '(11) 96528-7431', NULL, '2026-10-14 03:09:58'),
(33, 'Ashley', 'aradiantedemoura241@gmail.com', '50385758755', '2000-02-15', '$2y$10$xsN.c/W0LsNut72PIQI.0uiDM.06aFoFDj5uP6tXZeLZJs5DVJfh2', '', NULL, '2026-11-30 19:22:33'),
(34, 'Greggori', 'greggori@gmail.com', '51515158548', '2002-01-16', '$2y$10$RkkHYudw0wvmC7TjpGxTPeFvTC/Vx6s5A/bDpdSoiOFOdATJiFdYG', '', NULL, '2026-12-08 14:32:58');

-- --------------------------------------------------------

--
-- Estrutura para tabela `consultas`
--

CREATE TABLE `consultas` (
  `id_consulta` int(11) NOT NULL,
  `id_pet` int(11) NOT NULL,
  `id_funcionario` int(11) DEFAULT NULL,
  `id_cliente_criador` int(11) DEFAULT NULL,
  `id_funcionario_criador` int(11) DEFAULT NULL,
  `data_consulta` date NOT NULL,
  `hora_consulta` time NOT NULL,
  `tipo_atendimento` enum('Consulta','Atendimento de rotina','Exame','Vacina','Retorno') NOT NULL DEFAULT 'Consulta',
  `motivo` text DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `status` enum('Agendada','Confirmada','Em atendimento','Realizada','Cancelada','Falta') NOT NULL DEFAULT 'Agendada',
  `data_criacao` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `consultas`
--

INSERT INTO `consultas` (`id_consulta`, `id_pet`, `id_funcionario`, `id_cliente_criador`, `id_funcionario_criador`, `data_consulta`, `hora_consulta`, `tipo_atendimento`, `motivo`, `observacoes`, `status`, `data_criacao`) VALUES
(18, 15, 7, NULL, 10, '2026-10-13', '09:30:00', 'Atendimento de rotina', 'Calafrio', NULL, 'Cancelada', '2026-10-13 02:54:05'),
(20, 15, 7, 15, NULL, '2026-10-13', '10:30:00', 'Vacina', 'V8', NULL, 'Cancelada', '2026-10-13 04:10:31'),
(21, 15, 7, NULL, 10, '2026-10-14', '08:00:00', 'Exame', 'Exame de Sangue', 'Nenhuma', 'Cancelada', '2026-10-13 20:18:18'),
(22, 15, 7, NULL, 10, '2026-10-15', '09:00:00', 'Vacina', 'V8', 'Nenhuma', 'Cancelada', '2026-10-13 20:19:48'),
(23, 26, 7, NULL, 10, '2026-10-14', '08:30:00', 'Vacina', 'V10', 'Nenhuma', 'Agendada', '2026-10-14 03:16:00'),
(24, 23, 8, NULL, 10, '2026-10-22', '10:30:00', 'Exame', 'Hemograma', NULL, 'Agendada', '2026-10-14 03:16:19'),
(25, 27, 9, NULL, 10, '2026-10-16', '10:00:00', 'Consulta', 'Dor no Ouvido', NULL, 'Cancelada', '2026-10-14 15:32:51'),
(26, 28, 8, NULL, 10, '2026-10-16', '09:30:00', 'Vacina', 'V8', 'nenhuma', 'Cancelada', '2026-10-14 15:34:42'),
(27, 16, 9, NULL, 10, '2026-10-15', '09:30:00', 'Vacina', 'V10', NULL, 'Realizada', '2026-10-14 15:36:14'),
(30, 26, 7, NULL, 10, '2026-10-26', '09:30:00', 'Vacina', 'V8', NULL, 'Cancelada', '2026-10-25 23:34:01'),
(31, 26, 8, NULL, 10, '2026-10-26', '10:00:00', 'Consulta', 'Febre alta', NULL, 'Agendada', '2026-10-25 23:42:28'),
(32, 26, 9, NULL, 10, '2026-10-26', '09:30:00', 'Vacina', 'V8', NULL, 'Cancelada', '2026-10-25 23:59:39'),
(33, 28, 7, NULL, 10, '2026-10-26', '09:00:00', 'Vacina', 'V8', NULL, 'Realizada', '2026-10-26 00:14:34'),
(34, 16, 7, NULL, 10, '2026-10-27', '13:00:00', 'Consulta', 'Dor na pata', NULL, 'Realizada', '2026-10-27 00:08:33'),
(35, 16, 8, NULL, 10, '2026-10-27', '14:00:00', 'Vacina', 'V10', NULL, 'Realizada', '2026-10-27 00:19:50'),
(36, 16, 7, NULL, 10, '2026-10-27', '10:30:00', 'Exame', 'Hemograma', NULL, 'Realizada', '2026-10-27 00:20:05'),
(37, 24, 9, NULL, 10, '2026-10-27', '09:30:00', 'Consulta', 'Calafrio', NULL, 'Realizada', '2026-10-27 00:54:19'),
(38, 16, 7, NULL, 10, '2026-10-30', '10:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-10-29 01:50:21'),
(39, 24, 9, NULL, 10, '2026-10-29', '10:30:00', 'Consulta', 'Náuseas e falta de apetite', NULL, 'Agendada', '2026-10-29 02:05:55'),
(40, 15, 7, 15, NULL, '2026-10-29', '14:00:00', 'Exame', 'Hemograma', NULL, 'Agendada', '2026-10-29 03:03:20'),
(41, 15, 9, NULL, 10, '2026-02-03', '11:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-01-20 11:42:00'),
(42, 15, 7, NULL, 10, '2026-01-20', '16:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-01-20 11:26:00'),
(43, 16, 7, NULL, 10, '2026-01-26', '17:00:00', 'Consulta', 'Tosse persistente', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-01-16 14:48:00'),
(44, 16, 8, 28, NULL, '2026-01-20', '10:00:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-01-19 13:46:00'),
(45, 23, 7, NULL, 10, '2026-01-26', '15:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-01-24 11:23:00'),
(46, 24, 8, NULL, 10, '2026-01-10', '10:30:00', 'Consulta', 'Queda de pelo', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-01-08 17:27:00'),
(47, 24, 7, NULL, 10, '2026-01-09', '16:00:00', 'Vacina', 'Giárdia', NULL, 'Realizada', '2026-01-08 19:44:00'),
(48, 25, 8, 29, NULL, '2026-01-17', '08:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-01-15 12:10:00'),
(49, 25, 7, NULL, 10, '2026-01-16', '14:00:00', 'Consulta', 'Bolas de pelo e constipação', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-01-15 15:44:00'),
(50, 36, 7, NULL, 10, '2026-01-20', '10:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Falta', '2026-01-19 15:21:00'),
(51, 36, 9, 15, NULL, '2026-01-15', '11:00:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-01-12 20:44:00'),
(52, 37, 9, 15, NULL, '2026-01-23', '17:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-01-22 20:03:00'),
(53, 37, 7, NULL, 10, '2026-01-14', '13:30:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Realizada', '2026-01-03 20:57:00'),
(54, 37, 7, NULL, 10, '2026-01-05', '13:00:00', 'Consulta', 'Alergia nos olhos', 'Animal agitado; contenção necessária.', 'Realizada', '2026-01-01 21:18:00'),
(55, 39, 8, NULL, 10, '2026-02-02', '14:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-01-31 19:51:00'),
(56, 39, 7, NULL, 10, '2026-01-27', '11:30:00', 'Consulta', 'Dificuldade para urinar', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-01-23 13:25:00'),
(57, 39, 7, NULL, 10, '2026-01-23', '08:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-01-22 19:43:00'),
(58, 39, 9, NULL, 10, '2026-01-10', '10:00:00', 'Vacina', 'FeLV', 'Trazer carteira de vacinação.', 'Realizada', '2026-01-06 16:17:00'),
(59, 42, 9, NULL, 10, '2026-01-01', '15:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2025-12-18 12:01:00'),
(60, 44, 8, NULL, 10, '2026-01-13', '13:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-01-10 14:12:00'),
(61, 44, 7, NULL, 10, '2026-01-12', '10:00:00', 'Atendimento de rotina', 'Check-up geral', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-01-04 16:49:00'),
(62, 44, 7, 29, NULL, '2026-01-05', '08:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-01-04 21:05:00'),
(63, 45, 8, NULL, 10, '2026-02-05', '09:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-02-03 13:56:00'),
(64, 46, 9, NULL, 10, '2026-02-04', '13:00:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-01-24 11:11:00'),
(65, 46, 9, 30, NULL, '2026-01-28', '17:30:00', 'Consulta', 'Claudicação (manca de uma pata)', 'Animal bem-humorado e hidratado na chegada.', 'Cancelada', '2026-01-19 00:26:00'),
(66, 46, 7, 30, NULL, '2026-01-24', '09:30:00', 'Vacina', 'Leishmaniose', 'Revacinação anual.', 'Realizada', '2026-01-19 15:25:00'),
(67, 47, 8, NULL, 10, '2026-02-04', '08:00:00', 'Consulta', 'Queda de penas', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-01-31 12:25:00'),
(68, 47, 7, NULL, 10, '2026-01-24', '08:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-01-22 13:56:00'),
(69, 47, 7, NULL, 10, '2026-01-06', '15:30:00', 'Consulta', 'Falta de apetite', NULL, 'Cancelada', '2026-01-01 14:59:00'),
(70, 48, 7, NULL, 10, '2026-02-05', '11:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-01-22 19:49:00'),
(71, 48, 8, 31, NULL, '2026-01-02', '08:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2025-12-19 19:33:00'),
(72, 49, 9, NULL, 10, '2026-02-07', '09:30:00', 'Consulta', 'Dentes crescidos', NULL, 'Realizada', '2026-02-06 11:10:00'),
(73, 49, 8, 31, NULL, '2026-01-19', '17:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-01-12 21:42:00'),
(74, 49, 7, NULL, 10, '2026-01-03', '11:00:00', 'Atendimento de rotina', 'Corte de unhas', NULL, 'Cancelada', '2025-12-27 12:25:00'),
(75, 50, 8, 32, NULL, '2026-02-05', '16:00:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-02-03 17:28:00'),
(76, 50, 7, 32, NULL, '2026-01-28', '08:00:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-01-27 11:58:00'),
(77, 50, 7, NULL, 10, '2026-01-22', '13:00:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-01-14 23:18:00'),
(78, 50, 7, NULL, 10, '2026-01-09', '14:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-01-06 20:38:00'),
(79, 51, 9, NULL, 10, '2026-02-02', '08:00:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-01-26 12:51:00'),
(80, 51, 9, NULL, 10, '2026-01-28', '15:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-01-27 14:45:00'),
(104, 15, 9, NULL, 10, '2026-02-10', '14:00:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Check-up semestral.', 'Realizada', '2026-02-06 18:42:00'),
(105, 16, 8, NULL, 10, '2026-02-11', '13:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Falta', '2026-01-28 19:30:00'),
(106, 16, 7, NULL, 10, '2026-02-09', '11:00:00', 'Retorno', 'Retorno - Tosse persistente', NULL, 'Realizada', '2026-02-04 19:31:00'),
(107, 24, 8, NULL, 10, '2026-02-27', '08:00:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-02-25 18:33:00'),
(108, 27, 8, NULL, 10, '2026-03-06', '08:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-03-03 18:48:00'),
(109, 27, 9, NULL, 10, '2026-03-03', '13:30:00', 'Consulta', 'Mau hálito e tártaro', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-02-26 15:08:00'),
(110, 27, 8, NULL, 10, '2026-02-24', '15:30:00', 'Retorno', 'Retorno - Dor no ouvido', 'Trazer receita e medicações em uso.', 'Realizada', '2026-02-17 15:57:00'),
(111, 27, 8, NULL, 10, '2026-02-10', '11:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-02-09 15:37:00'),
(112, 27, 9, 31, NULL, '2026-02-09', '09:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Cancelada', '2026-02-02 22:57:00'),
(113, 36, 9, NULL, 10, '2026-02-27', '17:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Falta', '2026-02-17 12:26:00'),
(114, 36, 7, 15, NULL, '2026-02-25', '14:00:00', 'Vacina', 'Giárdia', NULL, 'Realizada', '2026-02-25 12:09:00'),
(115, 36, 8, NULL, 10, '2026-02-23', '14:00:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Realizada', '2026-02-19 18:58:00'),
(116, 36, 8, 15, NULL, '2026-02-13', '13:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-02-08 16:00:00'),
(117, 36, 8, 15, NULL, '2026-02-12', '10:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-02-05 19:09:00'),
(118, 38, 7, NULL, 10, '2026-03-02', '13:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-02-28 14:04:00'),
(119, 38, 7, NULL, 10, '2026-02-23', '10:30:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Realizada', '2026-02-18 18:19:00'),
(120, 38, 9, NULL, 10, '2026-02-20', '08:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-02-19 13:52:00'),
(121, 38, 7, NULL, 10, '2026-02-12', '11:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-01-29 16:27:00'),
(122, 39, 7, 16, NULL, '2026-03-04', '13:30:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-02-28 16:55:00'),
(123, 39, 7, NULL, 10, '2026-02-11', '08:00:00', 'Retorno', 'Retorno - Dificuldade para urinar', 'Reavaliação do tratamento.', 'Realizada', '2026-02-04 13:38:00'),
(124, 40, 7, NULL, 10, '2026-02-21', '08:00:00', 'Consulta', 'Falta de apetite', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-02-19 21:00:00'),
(125, 43, 8, NULL, 10, '2026-02-25', '15:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-02-14 21:15:00'),
(126, 44, 7, NULL, 10, '2026-02-07', '11:30:00', 'Vacina', 'FeLV', NULL, 'Realizada', '2026-02-03 16:58:00'),
(127, 46, 7, 30, NULL, '2026-02-10', '14:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Falta', '2026-02-05 18:56:00'),
(128, 46, 8, NULL, 10, '2026-02-09', '14:00:00', 'Consulta', 'Febre', NULL, 'Falta', '2026-02-05 14:36:00'),
(129, 47, 7, 30, NULL, '2026-02-27', '15:00:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-02-17 15:03:00'),
(130, 47, 8, NULL, 10, '2026-02-17', '15:00:00', 'Retorno', 'Retorno - Queda de penas', NULL, 'Realizada', '2026-02-16 15:06:00'),
(131, 48, 8, NULL, 10, '2026-03-03', '11:00:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', NULL, 'Falta', '2026-03-02 18:03:00'),
(132, 48, 8, NULL, 10, '2026-02-28', '10:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-02-14 14:52:00'),
(133, 48, 7, NULL, 10, '2026-02-20', '11:00:00', 'Retorno', 'Retorno - Vômito e diarreia', 'Trazer receita e medicações em uso.', 'Realizada', '2026-02-13 18:50:00'),
(134, 48, 7, 31, NULL, '2026-02-17', '15:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Falta', '2026-02-13 18:56:00'),
(135, 48, 8, 31, NULL, '2026-02-16', '11:30:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-02-11 21:03:00'),
(136, 49, 9, NULL, 10, '2026-02-25', '14:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-02-18 09:08:00'),
(137, 49, 9, NULL, 10, '2026-02-18', '08:30:00', 'Retorno', 'Retorno - Dentes crescidos', NULL, 'Realizada', '2026-02-13 11:34:00'),
(138, 50, 7, 32, NULL, '2026-02-20', '08:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-02-18 23:04:00'),
(139, 50, 8, NULL, 10, '2026-02-19', '13:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-02-14 18:06:00'),
(140, 51, 7, NULL, 10, '2026-03-07', '08:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-03-02 14:52:00'),
(141, 51, 7, 32, NULL, '2026-02-17', '09:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', 'Check-up semestral.', 'Realizada', '2026-02-13 13:56:00'),
(142, 51, 9, NULL, 10, '2026-02-16', '17:30:00', 'Retorno', 'Retorno - Claudicação (manca de uma pata)', 'Reavaliação do tratamento.', 'Realizada', '2026-02-11 20:50:00'),
(143, 51, 8, 32, NULL, '2026-02-12', '09:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-02-08 04:07:00'),
(167, 15, 7, 15, NULL, '2026-03-24', '17:00:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-03-14 14:43:00'),
(168, 15, 8, NULL, 10, '2026-03-11', '10:30:00', 'Atendimento de rotina', 'Corte de unhas', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-02-28 12:27:00'),
(169, 25, 8, 29, NULL, '2026-03-10', '16:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-03-08 17:19:00'),
(170, 27, 8, NULL, 10, '2026-03-17', '09:00:00', 'Retorno', 'Retorno - Alergia nos olhos', 'Trazer receita e medicações em uso.', 'Realizada', '2026-03-16 13:14:00'),
(171, 27, 8, NULL, 10, '2026-03-16', '15:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Falta', '2026-03-14 21:49:00'),
(172, 27, 8, 31, NULL, '2026-03-12', '13:30:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-03-06 00:34:00'),
(173, 27, 9, NULL, 10, '2026-03-11', '17:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Reavaliação do tratamento.', 'Realizada', '2026-03-10 13:53:00'),
(174, 27, 8, NULL, 10, '2026-03-10', '10:30:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Cancelada', '2026-03-06 18:43:00'),
(175, 27, 8, NULL, 10, '2026-03-09', '09:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-03-07 03:49:00'),
(176, 28, 7, NULL, 10, '2026-03-26', '11:30:00', 'Atendimento de rotina', 'Revisão anual', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-03-20 18:46:00'),
(177, 28, 8, NULL, 10, '2026-03-25', '08:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-03-21 17:11:00'),
(178, 28, 7, NULL, 10, '2026-03-24', '16:30:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Realizada', '2026-03-14 19:17:00'),
(179, 28, 9, NULL, 10, '2026-03-16', '16:00:00', 'Vacina', 'Giárdia', 'Vermifugação em dia.', 'Realizada', '2026-03-14 21:39:00'),
(180, 28, 7, 32, NULL, '2026-03-14', '08:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-03-07 18:15:00'),
(181, 28, 7, 32, NULL, '2026-03-13', '10:00:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-03-10 00:43:00'),
(182, 36, 7, NULL, 10, '2026-03-10', '10:30:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-03-06 12:05:00'),
(183, 39, 8, NULL, 10, '2026-03-24', '08:00:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Realizada', '2026-03-17 21:17:00'),
(184, 39, 7, NULL, 10, '2026-03-23', '17:00:00', 'Retorno', 'Retorno - Bolas de pelo e constipação', 'Trazer receita e medicações em uso.', 'Realizada', '2026-03-13 14:57:00'),
(185, 39, 7, NULL, 10, '2026-03-17', '15:30:00', 'Retorno', 'Retorno - Claudicação (manca de uma pata)', 'Reavaliação do tratamento.', 'Realizada', '2026-03-16 21:45:00'),
(186, 39, 7, 16, NULL, '2026-03-16', '10:30:00', 'Consulta', 'Bolas de pelo e constipação', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-03-06 18:31:00'),
(187, 39, 8, NULL, 10, '2026-03-10', '17:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-03-10 15:39:00'),
(188, 40, 8, NULL, 10, '2026-03-26', '13:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-03-25 11:22:00'),
(189, 40, 7, NULL, 10, '2026-03-21', '08:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-03-19 17:49:00'),
(190, 42, 9, 28, NULL, '2026-03-09', '13:00:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-03-06 19:19:00'),
(191, 43, 8, NULL, 10, '2026-03-16', '15:00:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Check-up semestral.', 'Realizada', '2026-03-06 17:27:00'),
(192, 44, 7, 29, NULL, '2026-03-23', '15:00:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-03-18 19:11:00'),
(193, 44, 8, 29, NULL, '2026-03-19', '08:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-03-18 21:13:00'),
(194, 47, 7, NULL, 10, '2026-03-28', '10:00:00', 'Consulta', 'Penas arrepiadas e apatia', NULL, 'Realizada', '2026-03-27 14:16:00'),
(195, 47, 7, NULL, 10, '2026-03-27', '17:30:00', 'Consulta', 'Bico crescido demais', NULL, 'Realizada', '2026-03-26 21:08:00'),
(196, 47, 7, NULL, 10, '2026-03-07', '10:00:00', 'Retorno', 'Retorno - Espirros e secreção nasal', NULL, 'Realizada', '2026-03-07 11:30:00'),
(197, 48, 7, NULL, 10, '2026-03-25', '14:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-03-20 11:24:00'),
(198, 48, 7, NULL, 10, '2026-03-12', '09:30:00', 'Consulta', 'Ferida na pata', NULL, 'Falta', '2026-03-10 02:13:00'),
(199, 48, 8, NULL, 10, '2026-03-09', '08:30:00', 'Retorno', 'Retorno - Dor no ouvido', NULL, 'Realizada', '2026-03-07 12:01:00'),
(200, 49, 7, 31, NULL, '2026-03-26', '10:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-03-22 23:26:00'),
(201, 49, 9, 31, NULL, '2026-03-24', '17:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-03-23 22:15:00'),
(202, 49, 8, NULL, 10, '2026-03-13', '09:00:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Cancelada', '2026-03-07 11:13:00'),
(203, 49, 8, NULL, 10, '2026-03-11', '09:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-03-10 18:01:00'),
(204, 49, 7, NULL, 10, '2026-03-10', '13:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-02-24 20:15:00'),
(205, 50, 7, 32, NULL, '2026-03-09', '17:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-03-08 15:49:00'),
(206, 51, 7, NULL, 10, '2026-03-28', '09:30:00', 'Consulta', 'Mau hálito e tártaro', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-03-21 18:33:00'),
(230, 15, 7, NULL, 10, '2026-04-07', '09:00:00', 'Retorno', 'Retorno - Espirros e secreção nasal', 'Reavaliação do tratamento.', 'Realizada', '2026-04-03 11:44:00'),
(231, 16, 8, NULL, 10, '2026-04-13', '11:30:00', 'Retorno', 'Retorno - Dor no ouvido', NULL, 'Realizada', '2026-04-06 13:05:00'),
(232, 16, 8, NULL, 10, '2026-04-02', '13:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-03-26 18:57:00'),
(233, 24, 8, NULL, 10, '2026-04-16', '10:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-04-15 19:27:00'),
(234, 24, 9, NULL, 10, '2026-04-13', '08:30:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Trazer receita e medicações em uso.', 'Realizada', '2026-04-11 19:31:00'),
(235, 24, 7, NULL, 10, '2026-04-07', '17:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-04-07 18:53:00'),
(236, 24, 9, NULL, 10, '2026-03-28', '11:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-03-14 18:08:00'),
(237, 25, 8, NULL, 10, '2026-04-15', '17:00:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-04-10 11:58:00'),
(238, 27, 8, NULL, 10, '2026-04-13', '08:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-04-11 13:49:00'),
(239, 27, 9, NULL, 10, '2026-04-11', '08:30:00', 'Retorno', 'Retorno - Ferida na pata', NULL, 'Realizada', '2026-04-07 17:18:00'),
(240, 27, 9, 31, NULL, '2026-04-08', '08:30:00', 'Vacina', 'Leishmaniose', 'Revacinação anual.', 'Realizada', '2026-04-03 19:29:00'),
(241, 27, 9, NULL, 10, '2026-04-03', '15:00:00', 'Consulta', 'Ferida na pata', NULL, 'Realizada', '2026-03-31 20:40:00'),
(242, 27, 8, 31, NULL, '2026-03-31', '09:00:00', 'Vacina', 'Giárdia', 'Trazer carteira de vacinação.', 'Realizada', '2026-03-30 18:05:00'),
(243, 28, 9, NULL, 10, '2026-04-17', '09:30:00', 'Consulta', 'Claudicação (manca de uma pata)', 'Tutor solicita orçamento de exames complementares.', 'Cancelada', '2026-04-16 13:14:00'),
(244, 28, 8, NULL, 10, '2026-04-16', '10:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Falta', '2026-04-15 11:06:00'),
(245, 28, 9, 32, NULL, '2026-04-15', '11:00:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Check-up semestral.', 'Realizada', '2026-04-08 15:29:00'),
(246, 28, 9, 32, NULL, '2026-04-06', '16:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-04-03 21:39:00'),
(247, 28, 8, NULL, 10, '2026-04-01', '09:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-03-31 14:56:00'),
(248, 36, 9, NULL, 10, '2026-04-01', '13:30:00', 'Atendimento de rotina', 'Check-up geral', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-03-26 20:37:00'),
(249, 37, 7, 15, NULL, '2026-04-11', '08:00:00', 'Consulta', 'Tosse persistente', NULL, 'Falta', '2026-04-04 17:36:00'),
(250, 37, 7, NULL, 10, '2026-04-10', '15:30:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-04-04 18:45:00'),
(251, 37, 7, NULL, 10, '2026-03-28', '10:30:00', 'Consulta', 'Ferida na pata', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-03-26 18:53:00'),
(252, 38, 7, 16, NULL, '2026-04-04', '08:30:00', 'Vacina', 'Leishmaniose', NULL, 'Realizada', '2026-03-31 20:49:00'),
(253, 39, 8, NULL, 10, '2026-04-11', '08:30:00', 'Retorno', 'Retorno - Dor no ouvido', NULL, 'Cancelada', '2026-04-05 08:13:00'),
(254, 39, 7, NULL, 10, '2026-04-07', '14:00:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-03-29 11:05:00'),
(255, 39, 8, NULL, 10, '2026-04-02', '16:30:00', 'Consulta', 'Dor no ouvido', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-03-19 17:08:00'),
(256, 40, 9, 20, NULL, '2026-04-10', '10:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-04-09 00:22:00'),
(257, 40, 7, 20, NULL, '2026-04-04', '09:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Cancelada', '2026-03-26 02:21:00'),
(258, 45, 7, NULL, 10, '2026-04-14', '09:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Falta', '2026-04-10 11:36:00'),
(259, 45, 7, NULL, 10, '2026-04-02', '11:00:00', 'Consulta', 'Espirros e secreção nasal', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-03-31 11:12:00'),
(260, 46, 8, 30, NULL, '2026-04-08', '11:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-03-25 10:58:00'),
(261, 46, 8, NULL, 10, '2026-04-04', '08:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-03-29 18:22:00'),
(262, 47, 7, NULL, 10, '2026-04-13', '09:00:00', 'Retorno', 'Retorno - Penas arrepiadas e apatia', 'Reavaliação do tratamento.', 'Realizada', '2026-04-11 14:55:00'),
(263, 47, 7, NULL, 10, '2026-04-08', '14:30:00', 'Retorno', 'Retorno - Bico crescido demais', NULL, 'Realizada', '2026-03-28 15:40:00'),
(264, 50, 9, NULL, 10, '2026-04-15', '17:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-04-11 18:47:00'),
(265, 50, 7, NULL, 10, '2026-04-09', '17:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-04-08 11:12:00'),
(266, 50, 8, NULL, 10, '2026-04-06', '11:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-04-04 16:13:00'),
(267, 51, 7, NULL, 10, '2026-04-14', '13:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-04-11 12:02:00'),
(268, 51, 7, 32, NULL, '2026-04-13', '13:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-04-06 15:07:00'),
(269, 51, 7, NULL, 10, '2026-04-08', '17:30:00', 'Retorno', 'Retorno - Mau hálito e tártaro', NULL, 'Realizada', '2026-03-28 16:08:00'),
(293, 16, 9, 28, NULL, '2026-05-09', '11:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-05-06 17:21:00'),
(294, 23, 7, NULL, 10, '2026-05-08', '14:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Falta', '2026-05-07 11:12:00'),
(295, 24, 7, NULL, 10, '2026-05-04', '09:30:00', 'Retorno', 'Retorno - Febre', 'Reavaliação do tratamento.', 'Realizada', '2026-05-02 16:03:00'),
(296, 24, 7, NULL, 10, '2026-04-21', '13:30:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-04-14 12:39:00'),
(297, 24, 7, NULL, 10, '2026-04-17', '10:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', 'Trazer receita e medicações em uso.', 'Realizada', '2026-04-13 16:36:00'),
(298, 27, 7, 31, NULL, '2026-05-02', '09:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Falta', '2026-04-30 19:25:00'),
(299, 27, 7, NULL, 10, '2026-04-25', '08:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', 'Check-up semestral.', 'Realizada', '2026-04-22 19:28:00'),
(300, 27, 7, NULL, 10, '2026-04-20', '16:30:00', 'Consulta', 'Febre', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-04-15 12:46:00'),
(301, 28, 7, 32, NULL, '2026-05-08', '11:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-05-06 22:22:00'),
(302, 28, 7, NULL, 10, '2026-04-22', '16:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-04-18 18:48:00'),
(303, 36, 7, 15, NULL, '2026-05-02', '09:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-04-28 21:50:00'),
(304, 36, 8, NULL, 10, '2026-05-01', '16:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-04-30 17:29:00'),
(305, 37, 7, NULL, 10, '2026-05-07', '13:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-05-06 13:08:00'),
(306, 37, 8, NULL, 10, '2026-04-20', '10:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-04-13 14:09:00'),
(307, 38, 7, 16, NULL, '2026-04-28', '14:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-04-28 00:23:00'),
(308, 39, 8, NULL, 10, '2026-04-21', '10:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-04-12 05:55:00'),
(309, 40, 8, NULL, 10, '2026-04-29', '10:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-04-27 17:20:00'),
(310, 40, 7, 20, NULL, '2026-04-27', '17:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-04-23 11:54:00'),
(311, 42, 7, NULL, 10, '2026-05-09', '10:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-05-05 11:22:00'),
(312, 42, 9, NULL, 10, '2026-05-06', '13:30:00', 'Consulta', 'Febre', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-05-02 16:25:00'),
(313, 42, 9, 28, NULL, '2026-04-28', '10:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Check-up semestral.', 'Realizada', '2026-04-25 16:34:00'),
(314, 43, 7, 28, NULL, '2026-04-20', '10:00:00', 'Atendimento de rotina', 'Vermifugação', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-04-18 21:47:00'),
(315, 44, 7, NULL, 10, '2026-05-08', '13:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-05-07 21:59:00'),
(316, 45, 9, NULL, 10, '2026-05-06', '14:30:00', 'Vacina', 'Antirrábica', NULL, 'Realizada', '2026-05-04 12:03:00'),
(317, 45, 9, NULL, 10, '2026-05-02', '10:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-05-01 21:36:00'),
(318, 46, 8, NULL, 10, '2026-05-12', '10:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-05-08 11:10:00'),
(319, 46, 7, 30, NULL, '2026-04-21', '09:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-04-15 21:46:00'),
(320, 47, 9, NULL, 10, '2026-05-08', '16:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-05-06 12:54:00'),
(321, 47, 7, NULL, 10, '2026-05-06', '15:00:00', 'Retorno', 'Retorno - Falta de apetite', NULL, 'Realizada', '2026-04-29 20:42:00'),
(322, 47, 8, NULL, 10, '2026-05-05', '10:00:00', 'Consulta', 'Queda de penas', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-05-02 15:04:00'),
(323, 47, 7, NULL, 10, '2026-04-21', '10:30:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-04-18 21:17:00'),
(324, 48, 8, NULL, 10, '2026-04-30', '08:00:00', 'Retorno', 'Retorno - Febre', 'Trazer receita e medicações em uso.', 'Realizada', '2026-04-25 19:57:00'),
(325, 48, 8, NULL, 10, '2026-04-20', '13:30:00', 'Consulta', 'Febre', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-04-16 20:22:00'),
(326, 49, 8, NULL, 10, '2026-05-09', '11:00:00', 'Consulta', 'Diarreia', NULL, 'Realizada', '2026-05-05 03:20:00'),
(327, 49, 8, NULL, 10, '2026-05-05', '09:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-05-04 12:56:00'),
(328, 51, 9, NULL, 10, '2026-05-11', '14:00:00', 'Retorno', 'Retorno - Tosse persistente', 'Trazer receita e medicações em uso.', 'Cancelada', '2026-05-09 19:38:00'),
(329, 51, 7, NULL, 10, '2026-05-08', '16:00:00', 'Retorno', 'Retorno - Bolas de pelo e constipação', 'Reavaliação do tratamento.', 'Cancelada', '2026-05-05 20:05:00'),
(330, 51, 9, NULL, 10, '2026-05-01', '14:30:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-04-24 13:40:00'),
(331, 51, 7, 32, NULL, '2026-04-27', '10:30:00', 'Consulta', 'Bolas de pelo e constipação', NULL, 'Realizada', '2026-04-20 10:09:00'),
(332, 51, 7, NULL, 10, '2026-04-25', '10:30:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Falta', '2026-04-11 18:07:00'),
(356, 15, 8, NULL, 10, '2026-05-25', '08:30:00', 'Retorno', 'Retorno - Perda de peso', 'Trazer receita e medicações em uso.', 'Realizada', '2026-05-22 19:33:00'),
(357, 15, 7, 15, NULL, '2026-05-19', '11:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-05-15 21:24:00'),
(358, 15, 8, NULL, 10, '2026-05-13', '11:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-05-11 14:56:00'),
(359, 16, 8, NULL, 10, '2026-05-26', '15:00:00', 'Consulta', 'Alergia nos olhos', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-05-23 21:53:00'),
(360, 16, 9, NULL, 10, '2026-05-14', '17:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Falta', '2026-05-12 16:45:00'),
(361, 24, 9, NULL, 10, '2026-05-28', '11:30:00', 'Consulta', 'Ferida na pata', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-05-21 13:15:00'),
(362, 25, 8, 29, NULL, '2026-05-22', '11:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-05-18 18:50:00'),
(363, 25, 8, NULL, 10, '2026-05-19', '09:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-05-16 12:22:00'),
(364, 27, 8, NULL, 10, '2026-05-25', '13:30:00', 'Retorno', 'Retorno - Queda de pelo', 'Reavaliação do tratamento.', 'Cancelada', '2026-05-23 12:48:00'),
(365, 27, 8, NULL, 10, '2026-05-14', '09:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-05-07 12:45:00'),
(366, 36, 8, 15, NULL, '2026-05-30', '08:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-05-23 15:07:00'),
(367, 36, 7, NULL, 10, '2026-05-14', '11:00:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Realizada', '2026-05-12 12:58:00'),
(368, 37, 9, NULL, 10, '2026-06-01', '09:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Reavaliação do tratamento.', 'Realizada', '2026-05-25 17:36:00'),
(369, 37, 9, NULL, 10, '2026-05-21', '13:00:00', 'Consulta', 'Mau hálito e tártaro', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-05-11 11:11:00'),
(370, 39, 9, NULL, 10, '2026-05-15', '10:00:00', 'Vacina', 'V5', NULL, 'Realizada', '2026-05-09 21:19:00'),
(371, 39, 7, NULL, 10, '2026-05-14', '16:30:00', 'Vacina', 'Antirrábica', 'Trazer carteira de vacinação.', 'Realizada', '2026-05-12 12:28:00'),
(372, 39, 7, 16, NULL, '2026-05-13', '11:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', 'Check-up semestral.', 'Realizada', '2026-05-11 13:53:00'),
(373, 40, 8, 20, NULL, '2026-05-21', '15:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-05-20 17:42:00'),
(374, 42, 7, NULL, 10, '2026-05-28', '08:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-05-26 21:01:00'),
(375, 42, 7, 28, NULL, '2026-05-27', '14:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-05-25 10:39:00'),
(376, 42, 8, NULL, 10, '2026-05-26', '13:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', 'Reavaliação do tratamento.', 'Cancelada', '2026-05-23 11:29:00'),
(377, 42, 7, NULL, 10, '2026-05-25', '11:30:00', 'Retorno', 'Retorno - Tosse persistente', NULL, 'Realizada', '2026-05-25 12:42:00'),
(378, 42, 8, NULL, 10, '2026-05-18', '08:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-05-16 16:38:00'),
(379, 42, 7, NULL, 10, '2026-05-15', '10:00:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-05-13 18:41:00'),
(380, 45, 7, 29, NULL, '2026-05-23', '08:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Cancelada', '2026-05-22 10:28:00'),
(381, 45, 8, NULL, 10, '2026-05-15', '08:30:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-05-13 11:56:00'),
(382, 46, 7, NULL, 10, '2026-05-30', '11:30:00', 'Consulta', 'Falta de apetite', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-05-25 11:25:00'),
(383, 46, 9, NULL, 10, '2026-05-29', '08:00:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-05-27 14:25:00'),
(384, 46, 9, NULL, 10, '2026-05-28', '09:30:00', 'Consulta', 'Ferida na pata', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-05-21 20:02:00'),
(385, 46, 7, NULL, 10, '2026-05-27', '15:30:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-05-13 13:34:00'),
(386, 46, 7, NULL, 10, '2026-05-26', '11:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', NULL, 'Falta', '2026-05-19 20:31:00'),
(387, 46, 7, 30, NULL, '2026-05-18', '08:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-05-18 00:16:00'),
(388, 47, 9, NULL, 10, '2026-05-21', '16:30:00', 'Retorno', 'Retorno - Perda de peso', 'Reavaliação do tratamento.', 'Realizada', '2026-05-07 16:29:00'),
(389, 47, 8, NULL, 10, '2026-05-18', '11:00:00', 'Retorno', 'Retorno - Queda de penas', NULL, 'Realizada', '2026-05-11 20:43:00'),
(390, 47, 9, NULL, 10, '2026-05-15', '08:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-05-13 15:35:00'),
(391, 49, 9, NULL, 10, '2026-06-02', '10:30:00', 'Retorno', 'Retorno - Dentes crescidos', NULL, 'Realizada', '2026-05-28 17:05:00'),
(392, 49, 9, NULL, 10, '2026-05-18', '08:00:00', 'Consulta', 'Dentes crescidos', NULL, 'Realizada', '2026-05-08 16:36:00'),
(393, 50, 7, 32, NULL, '2026-05-23', '10:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-05-21 00:00:00'),
(394, 50, 7, NULL, 10, '2026-05-21', '11:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-05-11 15:03:00'),
(395, 50, 7, NULL, 10, '2026-05-12', '17:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-05-09 18:26:00'),
(419, 15, 9, NULL, 10, '2026-06-04', '10:30:00', 'Atendimento de rotina', 'Corte de unhas', 'Check-up semestral.', 'Realizada', '2026-05-25 21:46:00'),
(420, 16, 7, NULL, 10, '2026-06-22', '11:00:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Check-up semestral.', 'Realizada', '2026-06-20 11:19:00'),
(421, 16, 7, NULL, 10, '2026-06-19', '11:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-06-19 12:59:00'),
(422, 23, 8, NULL, 10, '2026-06-22', '16:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Cancelada', '2026-06-19 19:24:00'),
(423, 23, 7, 16, NULL, '2026-06-19', '09:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-06-14 10:23:00'),
(424, 23, 7, NULL, 10, '2026-06-05', '17:30:00', 'Vacina', 'Antirrábica', NULL, 'Cancelada', '2026-06-04 14:13:00'),
(425, 24, 9, NULL, 10, '2026-06-08', '13:00:00', 'Retorno', 'Retorno - Ferida na pata', NULL, 'Falta', '2026-05-29 11:54:00'),
(426, 25, 8, NULL, 10, '2026-06-15', '08:00:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', 'Reavaliação do tratamento.', 'Realizada', '2026-06-13 17:21:00'),
(427, 25, 8, NULL, 10, '2026-06-02', '13:30:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-06-02 14:31:00'),
(428, 26, 7, NULL, 10, '2026-06-22', '15:00:00', 'Consulta', 'Perda de peso', NULL, 'Falta', '2026-06-08 15:36:00'),
(429, 27, 8, NULL, 10, '2026-06-10', '17:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Cancelada', '2026-06-09 15:42:00'),
(430, 28, 7, 32, NULL, '2026-06-02', '13:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Check-up semestral.', 'Cancelada', '2026-05-19 16:21:00'),
(431, 36, 8, NULL, 10, '2026-06-19', '11:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-06-18 21:21:00'),
(432, 36, 9, NULL, 10, '2026-06-12', '09:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Falta', '2026-06-02 21:24:00'),
(433, 37, 8, NULL, 10, '2026-06-11', '11:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-06-09 11:41:00'),
(434, 38, 8, NULL, 10, '2026-06-19', '10:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-06-17 20:00:00'),
(435, 38, 8, NULL, 10, '2026-06-11', '11:00:00', 'Atendimento de rotina', 'Check-up geral', 'Check-up semestral.', 'Realizada', '2026-06-01 16:44:00'),
(436, 38, 9, NULL, 10, '2026-06-06', '10:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-06-04 12:40:00'),
(437, 38, 7, NULL, 10, '2026-06-04', '16:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-05-30 20:27:00'),
(438, 39, 8, NULL, 10, '2026-06-22', '14:00:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-06-15 15:59:00'),
(439, 39, 9, NULL, 10, '2026-06-08', '16:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-06-03 20:51:00'),
(440, 40, 9, 20, NULL, '2026-06-17', '14:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-06-14 19:38:00'),
(441, 42, 8, NULL, 10, '2026-06-17', '11:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-06-15 00:23:00'),
(442, 43, 7, 28, NULL, '2026-06-09', '15:00:00', 'Consulta', 'Mau hálito e tártaro', 'Animal agitado; contenção necessária.', 'Falta', '2026-06-07 22:53:00'),
(443, 43, 8, 28, NULL, '2026-06-05', '08:30:00', 'Consulta', 'Dor no ouvido', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-05-22 15:15:00'),
(444, 44, 9, NULL, 10, '2026-06-10', '09:30:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-06-06 17:50:00'),
(445, 45, 8, NULL, 10, '2026-06-22', '17:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-06-17 13:37:00'),
(446, 45, 8, NULL, 10, '2026-06-17', '11:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-06-12 12:40:00'),
(447, 45, 9, NULL, 10, '2026-06-13', '09:30:00', 'Vacina', 'FeLV', NULL, 'Realizada', '2026-06-10 20:46:00'),
(448, 45, 9, NULL, 10, '2026-06-11', '11:00:00', 'Consulta', 'Ferida na pata', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-06-04 19:43:00'),
(449, 46, 7, NULL, 10, '2026-06-13', '09:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Trazer receita e medicações em uso.', 'Realizada', '2026-06-06 20:08:00'),
(450, 46, 9, NULL, 10, '2026-06-08', '17:00:00', 'Retorno', 'Retorno - Ferida na pata', NULL, 'Realizada', '2026-05-25 19:23:00'),
(451, 47, 7, NULL, 10, '2026-06-17', '08:30:00', 'Atendimento de rotina', 'Corte de unhas', NULL, 'Realizada', '2026-06-16 16:43:00'),
(452, 47, 7, NULL, 10, '2026-06-12', '16:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-06-11 17:15:00'),
(453, 48, 7, NULL, 10, '2026-06-15', '15:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-06-13 18:58:00'),
(454, 49, 8, NULL, 10, '2026-06-23', '10:00:00', 'Retorno', 'Retorno - Falta de apetite', NULL, 'Cancelada', '2026-06-22 17:43:00'),
(455, 49, 8, NULL, 10, '2026-06-09', '15:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-06-06 17:12:00'),
(456, 50, 9, NULL, 10, '2026-06-18', '10:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-06-04 17:08:00'),
(457, 50, 7, NULL, 10, '2026-06-05', '17:00:00', 'Retorno', 'Retorno - Perda de peso', NULL, 'Realizada', '2026-05-29 17:08:00'),
(458, 50, 7, 32, NULL, '2026-06-03', '11:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-05-27 22:07:00'),
(482, 15, 7, 15, NULL, '2026-07-04', '11:00:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-06-29 14:34:00'),
(483, 23, 7, NULL, 10, '2026-07-07', '13:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-07-04 19:49:00'),
(484, 23, 8, 16, NULL, '2026-07-04', '10:00:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Tutor relata início dos sintomas há 3 dias.', 'Cancelada', '2026-07-02 10:06:00'),
(485, 23, 9, 16, NULL, '2026-06-23', '11:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-06-09 19:05:00'),
(486, 24, 9, NULL, 10, '2026-06-29', '15:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-06-23 03:15:00'),
(487, 25, 7, NULL, 10, '2026-06-26', '15:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-06-24 21:03:00'),
(488, 27, 9, NULL, 10, '2026-07-02', '10:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-06-30 13:23:00'),
(489, 27, 9, 31, NULL, '2026-07-01', '11:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-06-17 15:06:00'),
(490, 27, 9, NULL, 10, '2026-06-26', '09:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-06-24 12:29:00'),
(491, 28, 7, NULL, 10, '2026-07-02', '09:30:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Animal agitado; contenção necessária.', 'Realizada', '2026-06-27 14:14:00'),
(492, 38, 9, NULL, 10, '2026-07-07', '10:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-07-04 15:27:00'),
(493, 38, 8, NULL, 10, '2026-07-06', '14:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-07-01 15:47:00'),
(494, 38, 8, NULL, 10, '2026-07-03', '11:00:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Realizada', '2026-07-02 02:01:00'),
(495, 38, 9, 16, NULL, '2026-07-02', '16:00:00', 'Atendimento de rotina', 'Check-up geral', 'Check-up semestral.', 'Realizada', '2026-06-30 13:34:00'),
(496, 38, 8, 16, NULL, '2026-06-26', '08:00:00', 'Consulta', 'Queda de pelo', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-06-24 13:56:00'),
(497, 39, 8, NULL, 10, '2026-06-23', '11:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Check-up semestral.', 'Realizada', '2026-06-18 16:28:00'),
(498, 40, 7, NULL, 10, '2026-07-06', '08:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-07-04 16:30:00'),
(499, 40, 7, NULL, 10, '2026-06-30', '17:00:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-06-27 14:46:00'),
(500, 42, 8, NULL, 10, '2026-07-01', '08:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-06-29 11:12:00'),
(501, 42, 8, NULL, 10, '2026-06-29', '16:00:00', 'Retorno', 'Retorno - Queda de pelo', 'Reavaliação do tratamento.', 'Realizada', '2026-06-24 18:23:00'),
(502, 43, 9, NULL, 10, '2026-06-23', '13:00:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-06-19 20:40:00'),
(503, 44, 7, NULL, 10, '2026-07-04', '10:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-06-29 16:50:00'),
(504, 44, 9, NULL, 10, '2026-07-03', '13:30:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-06-30 15:21:00'),
(505, 44, 8, 29, NULL, '2026-06-30', '10:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-06-27 22:38:00'),
(506, 45, 9, NULL, 10, '2026-07-06', '11:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-07-04 13:59:00'),
(507, 46, 7, NULL, 10, '2026-07-03', '10:00:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Cancelada', '2026-06-29 15:10:00'),
(508, 46, 7, NULL, 10, '2026-07-01', '13:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Cancelada', '2026-06-29 15:29:00'),
(509, 46, 9, NULL, 10, '2026-06-27', '08:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-06-26 11:19:00'),
(510, 47, 7, NULL, 10, '2026-06-30', '11:00:00', 'Consulta', 'Penas arrepiadas e apatia', 'Tutor relata início dos sintomas há 3 dias.', 'Falta', '2026-06-27 12:47:00'),
(511, 47, 9, NULL, 10, '2026-06-26', '14:00:00', 'Consulta', 'Bico crescido demais', NULL, 'Falta', '2026-06-19 11:52:00'),
(512, 47, 9, NULL, 10, '2026-06-25', '16:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Falta', '2026-06-23 17:59:00'),
(513, 47, 7, NULL, 10, '2026-06-23', '13:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-06-22 15:26:00'),
(514, 48, 9, NULL, 10, '2026-07-04', '10:00:00', 'Retorno', 'Retorno - Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-06-24 15:49:00'),
(515, 48, 9, NULL, 10, '2026-06-24', '09:00:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-06-20 17:27:00'),
(516, 48, 9, NULL, 10, '2026-06-23', '10:30:00', 'Consulta', 'Vômito e diarreia', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-06-23 02:40:00'),
(517, 49, 7, 31, NULL, '2026-07-03', '15:00:00', 'Atendimento de rotina', 'Corte de unhas', NULL, 'Realizada', '2026-06-26 11:49:00'),
(518, 50, 9, NULL, 10, '2026-06-29', '10:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Trazer receita e medicações em uso.', 'Realizada', '2026-06-25 11:19:00'),
(519, 50, 7, NULL, 10, '2026-06-27', '11:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-06-24 16:51:00'),
(520, 51, 7, NULL, 10, '2026-07-07', '16:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-07-03 11:39:00'),
(521, 51, 7, NULL, 10, '2026-06-24', '16:30:00', 'Vacina', 'FeLV', NULL, 'Realizada', '2026-06-23 17:07:00'),
(545, 16, 9, NULL, 10, '2026-07-09', '14:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-07-06 19:10:00'),
(546, 23, 7, NULL, 10, '2026-07-25', '11:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-07-11 13:36:00'),
(547, 23, 7, NULL, 10, '2026-07-15', '13:00:00', 'Retorno', 'Retorno - Perda de peso', NULL, 'Realizada', '2026-07-11 14:13:00'),
(548, 23, 8, NULL, 10, '2026-07-14', '15:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-07-11 16:52:00'),
(549, 24, 7, NULL, 10, '2026-07-21', '10:00:00', 'Consulta', 'Dor no ouvido', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-07-14 17:10:00'),
(550, 24, 7, NULL, 10, '2026-07-14', '11:00:00', 'Consulta', 'Falta de apetite', 'Animal agitado; contenção necessária.', 'Realizada', '2026-06-30 13:07:00'),
(551, 25, 9, NULL, 10, '2026-07-25', '11:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-07-18 20:32:00'),
(552, 26, 9, 30, NULL, '2026-07-27', '15:30:00', 'Atendimento de rotina', 'Check-up geral', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-07-17 18:32:00'),
(553, 27, 8, NULL, 10, '2026-07-15', '16:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-07-11 19:35:00'),
(554, 28, 7, NULL, 10, '2026-07-17', '10:30:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', 'Reavaliação do tratamento.', 'Realizada', '2026-07-16 18:44:00'),
(555, 28, 7, NULL, 10, '2026-07-10', '17:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-07-06 12:27:00'),
(556, 36, 7, 15, NULL, '2026-07-15', '16:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-07-14 20:48:00'),
(557, 37, 9, 15, NULL, '2026-07-11', '11:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-07-10 19:44:00'),
(558, 37, 9, NULL, 10, '2026-07-10', '08:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-07-07 13:04:00'),
(559, 38, 9, NULL, 10, '2026-07-24', '14:00:00', 'Retorno', 'Retorno - Ferida na pata', 'Reavaliação do tratamento.', 'Realizada', '2026-07-23 15:18:00'),
(560, 38, 9, 16, NULL, '2026-07-17', '13:30:00', 'Consulta', 'Ferida na pata', NULL, 'Realizada', '2026-07-13 22:31:00'),
(561, 38, 9, 16, NULL, '2026-07-13', '15:00:00', 'Consulta', 'Tosse persistente', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-07-08 01:26:00'),
(562, 39, 9, NULL, 10, '2026-07-10', '15:00:00', 'Consulta', 'Perda de peso', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-07-09 17:31:00'),
(563, 40, 8, NULL, 10, '2026-07-27', '14:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-07-25 14:34:00');
INSERT INTO `consultas` (`id_consulta`, `id_pet`, `id_funcionario`, `id_cliente_criador`, `id_funcionario_criador`, `data_consulta`, `hora_consulta`, `tipo_atendimento`, `motivo`, `observacoes`, `status`, `data_criacao`) VALUES
(564, 40, 9, NULL, 10, '2026-07-24', '17:00:00', 'Consulta', 'Vômito e diarreia', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-07-20 14:27:00'),
(565, 40, 7, NULL, 10, '2026-07-21', '15:30:00', 'Consulta', 'Claudicação (manca de uma pata)', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-07-18 18:47:00'),
(566, 40, 7, 20, NULL, '2026-07-13', '14:30:00', 'Consulta', 'Bolas de pelo e constipação', NULL, 'Realizada', '2026-07-11 22:32:00'),
(567, 40, 7, 20, NULL, '2026-07-08', '09:00:00', 'Vacina', 'FeLV', NULL, 'Realizada', '2026-06-28 20:51:00'),
(568, 42, 7, NULL, 10, '2026-07-14', '13:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-07-11 12:51:00'),
(569, 42, 8, NULL, 10, '2026-07-10', '10:00:00', 'Retorno', 'Retorno - Falta de apetite', NULL, 'Realizada', '2026-07-07 21:29:00'),
(570, 43, 8, NULL, 10, '2026-07-28', '08:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-07-27 13:49:00'),
(571, 45, 9, NULL, 10, '2026-07-18', '09:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Trazer receita e medicações em uso.', 'Realizada', '2026-07-14 13:50:00'),
(572, 45, 8, 29, NULL, '2026-07-11', '11:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-06-28 00:49:00'),
(573, 46, 9, 30, NULL, '2026-07-24', '13:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Falta', '2026-07-22 16:38:00'),
(574, 46, 8, NULL, 10, '2026-07-18', '09:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-07-14 11:43:00'),
(575, 46, 7, NULL, 10, '2026-07-17', '11:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-07-16 20:13:00'),
(576, 48, 7, NULL, 10, '2026-07-22', '15:00:00', 'Atendimento de rotina', 'Check-up geral', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-07-15 12:04:00'),
(577, 48, 9, 31, NULL, '2026-07-10', '17:00:00', 'Exame', 'Radiografia de quadril', NULL, 'Falta', '2026-07-06 21:34:00'),
(578, 48, 7, 31, NULL, '2026-07-08', '16:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-07-06 15:47:00'),
(579, 49, 7, NULL, 10, '2026-07-25', '10:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-07-22 11:34:00'),
(580, 50, 8, NULL, 10, '2026-07-27', '08:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', NULL, 'Realizada', '2026-07-25 11:20:00'),
(581, 50, 8, NULL, 10, '2026-07-18', '10:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-07-04 13:18:00'),
(582, 50, 9, NULL, 10, '2026-07-16', '08:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Check-up semestral.', 'Realizada', '2026-07-13 16:10:00'),
(583, 50, 7, 32, NULL, '2026-07-13', '17:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-07-03 13:49:00'),
(584, 51, 7, NULL, 10, '2026-07-18', '09:00:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Cancelada', '2026-07-08 18:43:00'),
(608, 15, 7, NULL, 10, '2026-08-12', '15:30:00', 'Consulta', 'Perda de peso', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-08-10 11:46:00'),
(609, 16, 8, NULL, 10, '2026-08-17', '08:30:00', 'Consulta', 'Dor no ouvido', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-08-14 18:22:00'),
(610, 16, 7, NULL, 10, '2026-08-13', '09:30:00', 'Retorno', 'Retorno - Claudicação (manca de uma pata)', 'Trazer receita e medicações em uso.', 'Realizada', '2026-07-30 19:39:00'),
(611, 16, 7, NULL, 10, '2026-08-04', '17:30:00', 'Consulta', 'Claudicação (manca de uma pata)', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-07-31 17:31:00'),
(612, 16, 9, NULL, 10, '2026-08-03', '11:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-07-20 20:45:00'),
(613, 16, 8, NULL, 10, '2026-07-31', '10:00:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Check-up semestral.', 'Realizada', '2026-07-25 14:39:00'),
(614, 24, 7, NULL, 10, '2026-08-17', '09:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-08-15 15:05:00'),
(615, 24, 8, NULL, 10, '2026-08-15', '09:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-08-13 12:32:00'),
(616, 24, 8, NULL, 10, '2026-08-11', '13:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-08-08 16:36:00'),
(617, 24, 7, NULL, 10, '2026-07-31', '11:00:00', 'Consulta', 'Pulgas e carrapatos', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-07-27 16:04:00'),
(618, 26, 7, NULL, 10, '2026-08-11', '16:30:00', 'Consulta', 'Diarreia', NULL, 'Realizada', '2026-07-28 14:22:00'),
(619, 27, 9, 31, NULL, '2026-08-12', '17:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-08-09 23:18:00'),
(620, 27, 8, NULL, 10, '2026-08-11', '10:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-08-10 14:31:00'),
(621, 28, 8, 32, NULL, '2026-08-07', '14:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-08-06 10:15:00'),
(622, 36, 7, NULL, 10, '2026-08-12', '13:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-08-10 19:04:00'),
(623, 37, 8, NULL, 10, '2026-08-05', '15:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-08-04 12:19:00'),
(624, 37, 7, NULL, 10, '2026-08-01', '11:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-07-29 19:25:00'),
(625, 37, 7, NULL, 10, '2026-07-31', '15:30:00', 'Vacina', 'FeLV', 'Vermifugação em dia.', 'Realizada', '2026-07-21 18:25:00'),
(626, 39, 7, 16, NULL, '2026-08-11', '11:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-08-10 20:12:00'),
(627, 39, 8, 16, NULL, '2026-08-05', '11:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Cancelada', '2026-08-01 16:52:00'),
(628, 40, 7, NULL, 10, '2026-08-08', '08:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-08-01 15:53:00'),
(629, 40, 9, 20, NULL, '2026-08-06', '09:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-08-02 15:43:00'),
(630, 40, 9, 20, NULL, '2026-07-31', '14:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Realizada', '2026-07-29 13:55:00'),
(631, 41, 7, 20, NULL, '2026-08-13', '13:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-08-12 21:09:00'),
(632, 42, 9, NULL, 10, '2026-08-08', '08:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-08-05 11:08:00'),
(633, 43, 7, 28, NULL, '2026-08-06', '16:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-08-01 23:14:00'),
(634, 43, 7, 28, NULL, '2026-07-29', '11:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-07-22 22:43:00'),
(635, 44, 7, 29, NULL, '2026-08-13', '15:00:00', 'Consulta', 'Espirros e secreção nasal', 'Tutor solicita orçamento de exames complementares.', 'Falta', '2026-08-08 10:01:00'),
(636, 44, 7, NULL, 10, '2026-08-11', '15:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Falta', '2026-08-11 16:35:00'),
(637, 44, 9, NULL, 10, '2026-08-10', '09:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Cancelada', '2026-08-07 20:00:00'),
(638, 45, 7, NULL, 10, '2026-08-19', '13:00:00', 'Consulta', 'Dor no ouvido', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-08-14 16:33:00'),
(639, 45, 9, 29, NULL, '2026-08-18', '11:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-08-18 12:22:00'),
(640, 45, 7, NULL, 10, '2026-08-17', '17:30:00', 'Retorno', 'Retorno - Vômito e diarreia', 'Trazer receita e medicações em uso.', 'Realizada', '2026-08-14 21:12:00'),
(641, 45, 7, NULL, 10, '2026-08-05', '16:00:00', 'Consulta', 'Febre', 'Animal agitado; contenção necessária.', 'Realizada', '2026-07-22 12:10:00'),
(642, 45, 7, NULL, 10, '2026-08-03', '16:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-08-01 15:22:00'),
(643, 46, 7, NULL, 10, '2026-08-06', '13:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Cancelada', '2026-08-04 17:20:00'),
(644, 47, 7, NULL, 10, '2026-08-01', '10:00:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-07-29 21:54:00'),
(645, 49, 9, NULL, 10, '2026-08-10', '10:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Falta', '2026-08-08 18:38:00'),
(646, 50, 7, NULL, 10, '2026-08-17', '08:30:00', 'Consulta', 'Febre', 'Animal agitado; contenção necessária.', 'Realizada', '2026-08-12 16:21:00'),
(647, 50, 9, NULL, 10, '2026-08-13', '15:00:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-08-06 11:07:00'),
(671, 16, 8, NULL, 10, '2026-08-29', '09:30:00', 'Retorno', 'Retorno - Dor no ouvido', 'Reavaliação do tratamento.', 'Realizada', '2026-08-28 16:02:00'),
(672, 23, 8, 16, NULL, '2026-08-31', '09:30:00', 'Atendimento de rotina', 'Revisão anual', 'Check-up semestral.', 'Realizada', '2026-08-28 16:32:00'),
(673, 24, 9, NULL, 10, '2026-08-26', '11:30:00', 'Vacina', 'Leishmaniose', NULL, 'Falta', '2026-08-22 12:37:00'),
(674, 25, 9, NULL, 10, '2026-08-27', '17:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-08-26 11:18:00'),
(675, 25, 7, NULL, 10, '2026-08-26', '09:00:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-08-22 17:31:00'),
(676, 26, 7, NULL, 10, '2026-08-25', '17:00:00', 'Retorno', 'Retorno - Diarreia', NULL, 'Realizada', '2026-08-22 16:03:00'),
(677, 27, 7, 31, NULL, '2026-09-03', '09:30:00', 'Consulta', 'Falta de apetite', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-08-29 21:32:00'),
(678, 27, 7, NULL, 10, '2026-09-01', '14:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-08-29 12:05:00'),
(679, 28, 9, NULL, 10, '2026-09-02', '11:30:00', 'Atendimento de rotina', 'Check-up geral', 'Check-up semestral.', 'Realizada', '2026-08-22 13:28:00'),
(680, 36, 8, NULL, 10, '2026-08-31', '17:00:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-08-24 19:15:00'),
(681, 36, 7, 15, NULL, '2026-08-29', '09:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-08-28 15:01:00'),
(682, 36, 7, NULL, 10, '2026-08-27', '16:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-08-26 20:07:00'),
(683, 36, 7, NULL, 10, '2026-08-26', '16:30:00', 'Vacina', 'Leishmaniose', NULL, 'Realizada', '2026-08-24 13:02:00'),
(684, 38, 9, NULL, 10, '2026-08-31', '15:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Cancelada', '2026-08-29 21:41:00'),
(685, 38, 9, 16, NULL, '2026-08-29', '11:30:00', 'Consulta', 'Mau hálito e tártaro', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-08-27 14:20:00'),
(686, 40, 7, NULL, 10, '2026-08-24', '10:30:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-08-22 13:50:00'),
(687, 40, 9, NULL, 10, '2026-08-22', '08:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-08-18 12:35:00'),
(688, 40, 9, NULL, 10, '2026-08-21', '09:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-08-20 14:24:00'),
(689, 40, 7, NULL, 10, '2026-08-20', '15:00:00', 'Retorno', 'Retorno - Alergia nos olhos', 'Trazer receita e medicações em uso.', 'Falta', '2026-08-15 12:01:00'),
(690, 40, 9, NULL, 10, '2026-08-19', '17:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Trazer receita e medicações em uso.', 'Cancelada', '2026-08-17 13:31:00'),
(691, 41, 7, NULL, 10, '2026-08-28', '15:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-08-25 18:34:00'),
(692, 41, 9, 20, NULL, '2026-08-26', '11:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-08-24 12:08:00'),
(693, 41, 7, NULL, 10, '2026-08-25', '16:00:00', 'Consulta', 'Diarreia', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-08-24 20:13:00'),
(694, 41, 8, NULL, 10, '2026-08-22', '11:30:00', 'Consulta', 'Falta de apetite', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-08-18 14:12:00'),
(695, 42, 8, NULL, 10, '2026-08-28', '09:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', 'Reavaliação do tratamento.', 'Realizada', '2026-08-21 20:05:00'),
(696, 42, 8, NULL, 10, '2026-08-20', '14:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-08-15 21:00:00'),
(697, 43, 8, 28, NULL, '2026-08-27', '15:30:00', 'Consulta', 'Perda de peso', NULL, 'Falta', '2026-08-20 19:36:00'),
(698, 43, 7, NULL, 10, '2026-08-26', '08:00:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Realizada', '2026-08-25 20:01:00'),
(699, 43, 8, NULL, 10, '2026-08-20', '09:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-08-13 15:58:00'),
(700, 43, 7, 28, NULL, '2026-08-19', '15:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-08-18 21:55:00'),
(701, 44, 7, NULL, 10, '2026-09-03', '13:00:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-08-27 13:35:00'),
(702, 45, 7, 29, NULL, '2026-08-22', '08:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Realizada', '2026-08-15 23:15:00'),
(703, 46, 8, NULL, 10, '2026-09-01', '17:30:00', 'Consulta', 'Febre', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-08-29 14:02:00'),
(704, 46, 8, NULL, 10, '2026-08-27', '17:00:00', 'Consulta', 'Coceira e vermelhidão na pele', 'Animal agitado; contenção necessária.', 'Realizada', '2026-08-22 16:33:00'),
(705, 48, 8, NULL, 10, '2026-09-02', '10:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-08-22 11:35:00'),
(706, 48, 8, NULL, 10, '2026-08-22', '08:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-08-20 11:41:00'),
(707, 50, 9, NULL, 10, '2026-08-25', '09:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-08-22 04:23:00'),
(708, 50, 7, NULL, 10, '2026-08-20', '15:30:00', 'Consulta', 'Tosse persistente', NULL, 'Cancelada', '2026-08-18 11:41:00'),
(709, 51, 9, 32, NULL, '2026-09-03', '13:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-09-01 19:02:00'),
(710, 51, 7, NULL, 10, '2026-08-19', '15:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Falta', '2026-08-14 12:56:00'),
(734, 16, 7, NULL, 10, '2026-09-18', '10:00:00', 'Consulta', 'Febre', NULL, 'Cancelada', '2026-09-11 12:34:00'),
(735, 16, 8, NULL, 10, '2026-09-15', '09:30:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Falta', '2026-09-08 13:11:00'),
(736, 16, 7, NULL, 10, '2026-09-14', '15:00:00', 'Consulta', 'Queda de pelo', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-09-07 18:00:00'),
(737, 16, 7, NULL, 10, '2026-09-09', '14:00:00', 'Consulta', 'Pulgas e carrapatos', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-07 11:38:00'),
(738, 16, 8, 28, NULL, '2026-09-07', '15:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-09-06 22:26:00'),
(739, 16, 8, NULL, 10, '2026-09-05', '11:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-09-03 13:25:00'),
(740, 23, 8, NULL, 10, '2026-09-08', '09:00:00', 'Vacina', 'Leishmaniose', NULL, 'Cancelada', '2026-09-04 21:26:00'),
(741, 23, 7, NULL, 10, '2026-09-07', '16:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-08-28 14:07:00'),
(742, 24, 9, NULL, 10, '2026-09-16', '14:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-09-15 19:09:00'),
(743, 25, 7, NULL, 10, '2026-09-17', '08:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Falta', '2026-09-03 21:42:00'),
(744, 25, 9, NULL, 10, '2026-09-08', '13:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Cancelada', '2026-08-29 11:26:00'),
(745, 26, 7, NULL, 10, '2026-09-11', '08:30:00', 'Consulta', 'Falta de apetite', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-04 11:40:00'),
(746, 26, 7, 30, NULL, '2026-09-09', '08:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-09-06 15:56:00'),
(747, 27, 7, NULL, 10, '2026-09-11', '09:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Trazer receita e medicações em uso.', 'Falta', '2026-09-09 18:56:00'),
(748, 28, 7, NULL, 10, '2026-09-16', '15:30:00', 'Retorno', 'Retorno - Tosse persistente', 'Trazer receita e medicações em uso.', 'Realizada', '2026-09-12 18:36:00'),
(749, 28, 7, NULL, 10, '2026-09-07', '11:30:00', 'Consulta', 'Tosse persistente', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-09-05 12:26:00'),
(750, 36, 8, NULL, 10, '2026-09-17', '16:00:00', 'Consulta', 'Dor no ouvido', 'Animal agitado; contenção necessária.', 'Realizada', '2026-09-15 20:35:00'),
(751, 36, 8, NULL, 10, '2026-09-09', '13:30:00', 'Consulta', 'Alergia nos olhos', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-09-09 13:05:00'),
(752, 36, 7, NULL, 10, '2026-09-08', '10:00:00', 'Retorno', 'Retorno - Pulgas e carrapatos', 'Reavaliação do tratamento.', 'Realizada', '2026-09-07 13:42:00'),
(753, 36, 7, 15, NULL, '2026-09-05', '11:00:00', 'Consulta', 'Mau hálito e tártaro', 'Animal agitado; contenção necessária.', 'Realizada', '2026-08-26 11:29:00'),
(754, 38, 9, NULL, 10, '2026-09-12', '10:30:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Reavaliação do tratamento.', 'Realizada', '2026-09-11 18:43:00'),
(755, 39, 7, NULL, 10, '2026-09-10', '15:00:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Cancelada', '2026-09-09 12:58:00'),
(756, 39, 7, NULL, 10, '2026-09-09', '14:30:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-09-04 11:20:00'),
(757, 40, 9, NULL, 10, '2026-09-14', '09:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-09-09 19:17:00'),
(758, 40, 8, 20, NULL, '2026-09-11', '13:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-08-28 23:02:00'),
(759, 40, 7, NULL, 10, '2026-09-08', '15:00:00', 'Retorno', 'Retorno - Tosse persistente', NULL, 'Realizada', '2026-09-07 18:06:00'),
(760, 40, 8, NULL, 10, '2026-09-04', '08:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-08-29 19:33:00'),
(761, 41, 7, NULL, 10, '2026-09-14', '14:00:00', 'Atendimento de rotina', 'Corte de unhas', NULL, 'Realizada', '2026-09-12 20:02:00'),
(762, 42, 9, NULL, 10, '2026-09-08', '09:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-09-07 15:58:00'),
(763, 43, 7, NULL, 10, '2026-09-19', '09:00:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-09-16 21:32:00'),
(764, 43, 7, NULL, 10, '2026-09-14', '10:00:00', 'Retorno', 'Retorno - Tosse persistente', NULL, 'Realizada', '2026-09-10 18:05:00'),
(765, 43, 7, NULL, 10, '2026-09-04', '08:00:00', 'Consulta', 'Tosse persistente', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-08-31 13:15:00'),
(766, 44, 9, NULL, 10, '2026-09-11', '09:30:00', 'Consulta', 'Mau hálito e tártaro', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-09-07 21:17:00'),
(767, 45, 7, NULL, 10, '2026-09-07', '15:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-09-07 13:55:00'),
(768, 47, 7, 30, NULL, '2026-09-19', '09:30:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-09-15 19:06:00'),
(769, 47, 8, NULL, 10, '2026-09-17', '13:30:00', 'Consulta', 'Queda de penas', NULL, 'Realizada', '2026-09-03 20:30:00'),
(770, 48, 7, NULL, 10, '2026-09-10', '14:00:00', 'Atendimento de rotina', 'Vermifugação', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-09-09 14:23:00'),
(771, 49, 7, NULL, 10, '2026-09-18', '17:00:00', 'Atendimento de rotina', 'Check-up geral', 'Check-up semestral.', 'Realizada', '2026-09-18 15:52:00'),
(772, 49, 9, NULL, 10, '2026-09-04', '14:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-09-01 18:35:00'),
(773, 50, 8, NULL, 10, '2026-09-14', '11:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-09-04 13:10:00'),
(797, 15, 8, NULL, 10, '2026-10-03', '09:30:00', 'Consulta', 'Queda de penas', NULL, 'Realizada', '2026-09-25 11:28:00'),
(798, 15, 8, 15, NULL, '2026-09-24', '17:30:00', 'Atendimento de rotina', 'Corte de unhas', NULL, 'Realizada', '2026-09-17 14:05:00'),
(799, 16, 9, 28, NULL, '2026-10-03', '08:30:00', 'Consulta', 'Perda de peso', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-10-01 17:17:00'),
(800, 16, 7, 28, NULL, '2026-09-28', '14:00:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-09-27 12:53:00'),
(801, 16, 7, NULL, 10, '2026-09-21', '10:30:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Realizada', '2026-09-18 20:33:00'),
(802, 16, 8, NULL, 10, '2026-09-19', '11:30:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-09-17 21:53:00'),
(803, 25, 8, 29, NULL, '2026-10-01', '13:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-09-28 16:52:00'),
(804, 25, 7, NULL, 10, '2026-09-24', '09:30:00', 'Vacina', 'FeLV', NULL, 'Realizada', '2026-09-17 17:17:00'),
(805, 26, 7, NULL, 10, '2026-09-29', '17:00:00', 'Consulta', 'Dentes crescidos', NULL, 'Falta', '2026-09-26 17:25:00'),
(806, 26, 7, NULL, 10, '2026-09-26', '11:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-09-24 18:26:00'),
(807, 26, 7, NULL, 10, '2026-09-24', '17:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Trazer receita e medicações em uso.', 'Realizada', '2026-09-23 18:27:00'),
(808, 28, 9, 32, NULL, '2026-10-02', '10:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Cancelada', '2026-09-30 22:36:00'),
(809, 28, 8, NULL, 10, '2026-10-01', '08:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-09-17 16:50:00'),
(810, 28, 9, 32, NULL, '2026-09-24', '09:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-09-21 10:54:00'),
(811, 28, 7, NULL, 10, '2026-09-23', '14:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-09-18 21:10:00'),
(812, 28, 9, NULL, 10, '2026-09-21', '10:30:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Falta', '2026-09-11 14:41:00'),
(813, 36, 7, NULL, 10, '2026-10-02', '11:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-09-29 14:12:00'),
(814, 36, 8, NULL, 10, '2026-09-29', '11:30:00', 'Retorno', 'Retorno - Dor no ouvido', 'Reavaliação do tratamento.', 'Realizada', '2026-09-22 19:09:00'),
(815, 36, 7, NULL, 10, '2026-09-21', '13:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Reavaliação do tratamento.', 'Realizada', '2026-09-07 17:35:00'),
(816, 37, 8, 15, NULL, '2026-10-02', '09:00:00', 'Consulta', 'Febre', 'Animal agitado; contenção necessária.', 'Cancelada', '2026-09-24 21:25:00'),
(817, 37, 7, 15, NULL, '2026-09-24', '14:30:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-09-14 14:22:00'),
(818, 39, 7, NULL, 10, '2026-09-29', '09:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-09-25 15:14:00'),
(819, 39, 7, NULL, 10, '2026-09-26', '08:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-09-24 17:53:00'),
(820, 39, 7, NULL, 10, '2026-09-22', '17:00:00', 'Retorno', 'Retorno - Tosse persistente', NULL, 'Cancelada', '2026-09-08 16:31:00'),
(821, 39, 8, NULL, 10, '2026-09-21', '11:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-09-07 15:51:00'),
(822, 39, 8, 16, NULL, '2026-09-19', '11:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-09-12 18:59:00'),
(823, 42, 7, 28, NULL, '2026-09-30', '09:00:00', 'Vacina', 'Giárdia', NULL, 'Realizada', '2026-09-26 23:16:00'),
(824, 44, 7, NULL, 10, '2026-09-26', '08:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-09-23 16:16:00'),
(825, 44, 7, NULL, 10, '2026-09-25', '16:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-09-24 20:01:00'),
(826, 44, 7, NULL, 10, '2026-09-23', '16:00:00', 'Consulta', 'Dificuldade para urinar', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-18 20:13:00'),
(827, 45, 8, NULL, 10, '2026-10-02', '17:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-09-26 16:16:00'),
(828, 45, 7, NULL, 10, '2026-09-23', '11:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Realizada', '2026-09-19 11:46:00'),
(829, 45, 8, NULL, 10, '2026-09-19', '10:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-09-12 21:44:00'),
(830, 46, 9, 30, NULL, '2026-09-29', '17:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-09-26 12:27:00'),
(831, 47, 8, NULL, 10, '2026-09-28', '13:00:00', 'Retorno', 'Retorno - Queda de penas', 'Trazer receita e medicações em uso.', 'Realizada', '2026-09-28 14:17:00'),
(832, 48, 7, NULL, 10, '2026-10-01', '16:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-09-17 14:38:00'),
(833, 48, 9, NULL, 10, '2026-09-21', '15:30:00', 'Vacina', 'Leishmaniose', NULL, 'Realizada', '2026-09-14 14:25:00'),
(834, 49, 7, 31, NULL, '2026-09-28', '11:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-09-24 00:32:00'),
(835, 50, 9, NULL, 10, '2026-09-23', '14:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-09-22 16:41:00'),
(836, 50, 7, 32, NULL, '2026-09-22', '14:00:00', 'Consulta', 'Falta de apetite', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-19 18:49:00'),
(860, 15, 8, NULL, 10, '2026-10-12', '09:00:00', 'Retorno', 'Retorno - Queda de penas', NULL, 'Realizada', '2026-10-11 01:39:00'),
(861, 16, 9, NULL, 10, '2026-10-13', '16:00:00', 'Retorno', 'Retorno - Perda de peso', NULL, 'Realizada', '2026-10-03 21:23:00'),
(862, 16, 7, NULL, 10, '2026-10-08', '17:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-10-03 21:05:00'),
(863, 24, 7, NULL, 10, '2026-10-07', '15:00:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-10-06 18:18:00'),
(864, 25, 9, 29, NULL, '2026-10-14', '17:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-10-01 00:21:00'),
(865, 27, 7, 31, NULL, '2026-10-12', '17:30:00', 'Vacina', 'Antirrábica', NULL, 'Realizada', '2026-09-28 20:09:00'),
(866, 27, 9, 31, NULL, '2026-10-08', '10:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-10-05 19:01:00'),
(867, 27, 7, NULL, 10, '2026-10-05', '13:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-09-21 16:43:00'),
(868, 28, 8, NULL, 10, '2026-10-14', '14:30:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-10-09 18:41:00'),
(869, 28, 8, 32, NULL, '2026-10-09', '11:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-10-07 13:11:00'),
(870, 28, 7, NULL, 10, '2026-10-03', '10:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-10-01 11:07:00'),
(871, 36, 8, NULL, 10, '2026-10-14', '10:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-10-03 15:58:00'),
(872, 36, 9, NULL, 10, '2026-10-13', '15:00:00', 'Retorno', 'Retorno - Claudicação (manca de uma pata)', 'Reavaliação do tratamento.', 'Realizada', '2026-10-10 13:44:00'),
(873, 36, 8, 15, NULL, '2026-10-07', '14:30:00', 'Consulta', 'Febre', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-10-02 18:10:00'),
(874, 36, 9, NULL, 10, '2026-10-06', '15:00:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-09-29 16:21:00'),
(875, 39, 8, NULL, 10, '2026-10-13', '15:00:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-10-08 11:53:00'),
(876, 39, 9, 16, NULL, '2026-10-05', '16:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-09-28 13:13:00'),
(877, 41, 7, 20, NULL, '2026-10-08', '10:00:00', 'Consulta', 'Espirros e secreção nasal', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-24 22:24:00'),
(878, 41, 8, NULL, 10, '2026-10-06', '10:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-10-05 14:51:00'),
(879, 43, 9, NULL, 10, '2026-10-03', '10:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-09-29 20:58:00'),
(880, 46, 8, NULL, 10, '2026-10-08', '10:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-10-05 15:13:00'),
(881, 47, 7, 30, NULL, '2026-10-12', '13:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-10-11 17:06:00'),
(882, 48, 7, NULL, 10, '2026-10-14', '16:30:00', 'Retorno', 'Retorno - Falta de apetite', 'Trazer receita e medicações em uso.', 'Falta', '2026-10-03 12:10:00'),
(883, 48, 9, NULL, 10, '2026-10-13', '13:30:00', 'Retorno', 'Retorno - Ferida na pata', NULL, 'Realizada', '2026-10-10 16:01:00'),
(884, 48, 7, NULL, 10, '2026-10-07', '08:30:00', 'Consulta', 'Pulgas e carrapatos', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-10-06 18:02:00'),
(885, 48, 9, 31, NULL, '2026-10-05', '11:00:00', 'Consulta', 'Ferida na pata', NULL, 'Realizada', '2026-10-03 12:03:00'),
(886, 50, 7, NULL, 10, '2026-10-10', '09:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-09-30 11:48:00'),
(891, 23, 8, 16, NULL, '2026-01-01', '14:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2025-12-29 17:35:00'),
(892, 15, 9, NULL, 10, '2026-01-12', '10:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-01-10 17:55:00'),
(893, 48, 7, NULL, 10, '2026-02-12', '11:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-02-11 17:55:00'),
(894, 38, 8, NULL, 10, '2026-02-24', '11:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-02-23 15:07:00'),
(895, 38, 9, NULL, 10, '2026-02-16', '08:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-02-13 21:25:00'),
(896, 38, 8, NULL, 10, '2026-01-06', '13:00:00', 'Vacina', 'Giárdia', NULL, 'Realizada', '2026-01-02 21:52:00'),
(897, 38, 7, NULL, 10, '2026-01-05', '08:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-01-03 11:10:00'),
(898, 43, 8, 28, NULL, '2026-02-26', '09:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-02-19 11:11:00'),
(899, 43, 8, NULL, 10, '2026-02-13', '15:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-02-06 18:47:00'),
(900, 43, 8, NULL, 10, '2026-02-07', '11:00:00', 'Vacina', 'Leishmaniose', NULL, 'Realizada', '2026-01-24 11:02:00'),
(901, 50, 7, NULL, 10, '2026-02-25', '10:30:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Cancelada', '2026-02-23 14:25:00'),
(902, 50, 7, 32, NULL, '2026-02-10', '15:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-02-08 00:20:00'),
(903, 28, 7, NULL, 10, '2026-01-19', '17:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-01-05 16:52:00'),
(904, 16, 9, 28, NULL, '2026-02-19', '16:00:00', 'Consulta', 'Mau hálito e tártaro', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-02-15 15:07:00'),
(905, 16, 9, NULL, 10, '2026-01-09', '14:00:00', 'Consulta', 'Febre', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-01-07 20:47:00'),
(906, 16, 9, NULL, 10, '2026-01-08', '15:00:00', 'Vacina', 'Giárdia', 'Trazer carteira de vacinação.', 'Realizada', '2026-01-03 21:27:00'),
(907, 46, 7, 30, NULL, '2026-03-05', '16:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-03-05 11:25:00'),
(908, 46, 7, NULL, 10, '2026-03-04', '17:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-02-28 19:18:00'),
(909, 46, 9, NULL, 10, '2026-02-05', '11:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-02-03 14:43:00'),
(910, 46, 7, NULL, 10, '2026-01-15', '17:30:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-01-13 17:59:00'),
(911, 25, 7, NULL, 10, '2026-02-05', '16:30:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-02-04 18:54:00'),
(912, 25, 7, NULL, 10, '2026-01-30', '16:00:00', 'Retorno', 'Retorno - Bolas de pelo e constipação', NULL, 'Realizada', '2026-01-29 12:53:00'),
(913, 45, 7, NULL, 10, '2026-02-02', '10:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-01-31 13:23:00'),
(914, 37, 7, 15, NULL, '2026-01-29', '09:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-01-25 18:08:00'),
(915, 47, 8, NULL, 10, '2026-02-26', '08:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-02-23 12:59:00'),
(916, 36, 7, NULL, 10, '2026-02-11', '16:30:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Realizada', '2026-02-07 20:08:00'),
(917, 36, 8, NULL, 10, '2026-02-09', '16:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-01-26 12:42:00'),
(918, 36, 7, NULL, 10, '2026-01-27', '14:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-01-27 11:48:00'),
(919, 51, 9, NULL, 10, '2026-03-02', '09:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Cancelada', '2026-02-26 14:10:00'),
(920, 51, 7, NULL, 10, '2026-02-05', '14:00:00', 'Consulta', 'Febre', 'Animal agitado; contenção necessária.', 'Realizada', '2026-01-31 18:05:00'),
(921, 27, 9, NULL, 10, '2026-02-16', '13:30:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-02-06 14:51:00'),
(922, 27, 9, NULL, 10, '2026-02-02', '13:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-01-28 16:24:00'),
(923, 27, 8, 31, NULL, '2026-01-15', '14:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-01-08 14:15:00'),
(924, 27, 8, NULL, 10, '2026-01-05', '09:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2025-12-29 14:11:00'),
(925, 24, 8, 20, NULL, '2026-02-19', '16:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-02-15 11:04:00'),
(926, 24, 7, NULL, 10, '2026-01-23', '09:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-01-22 14:19:00'),
(927, 49, 7, NULL, 10, '2026-01-24', '10:30:00', 'Retorno', 'Retorno - Espirros e secreção nasal', NULL, 'Realizada', '2026-01-22 15:10:00'),
(928, 49, 7, NULL, 10, '2026-01-12', '14:30:00', 'Consulta', 'Espirros e secreção nasal', NULL, 'Realizada', '2026-01-05 15:39:00'),
(929, 42, 8, NULL, 10, '2026-03-02', '17:00:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', 'Reavaliação do tratamento.', 'Realizada', '2026-02-28 19:30:00'),
(930, 42, 8, 28, NULL, '2026-02-23', '15:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-02-16 11:18:00'),
(954, 23, 8, NULL, 10, '2026-04-02', '11:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Falta', '2026-03-28 13:11:00'),
(955, 23, 9, 16, NULL, '2026-03-20', '16:00:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Check-up semestral.', 'Realizada', '2026-03-19 12:03:00'),
(956, 15, 8, 15, NULL, '2026-04-08', '17:30:00', 'Atendimento de rotina', 'Corte de unhas', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-03-29 17:28:00'),
(957, 15, 7, NULL, 10, '2026-03-18', '17:00:00', 'Consulta', 'Penas arrepiadas e apatia', NULL, 'Realizada', '2026-03-18 16:41:00'),
(958, 48, 7, 31, NULL, '2026-03-10', '09:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-03-10 00:40:00'),
(959, 43, 7, NULL, 10, '2026-04-15', '17:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-04-08 20:37:00'),
(960, 43, 9, 28, NULL, '2026-04-10', '15:00:00', 'Vacina', 'V10', NULL, 'Cancelada', '2026-04-10 13:51:00'),
(961, 43, 7, NULL, 10, '2026-04-08', '16:00:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Realizada', '2026-04-08 16:52:00'),
(962, 43, 7, 28, NULL, '2026-04-01', '17:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-03-22 16:27:00'),
(963, 43, 7, 28, NULL, '2026-03-31', '13:30:00', 'Vacina', 'Giárdia', NULL, 'Realizada', '2026-03-29 21:58:00'),
(964, 50, 8, NULL, 10, '2026-03-13', '10:30:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-03-11 12:44:00'),
(965, 28, 7, NULL, 10, '2026-04-18', '11:00:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-04-13 15:40:00'),
(966, 16, 7, 28, NULL, '2026-04-15', '16:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-04-13 18:40:00'),
(967, 16, 9, 28, NULL, '2026-04-14', '08:30:00', 'Vacina', 'Antirrábica', 'Trazer carteira de vacinação.', 'Realizada', '2026-04-12 19:07:00'),
(968, 16, 8, NULL, 10, '2026-04-10', '08:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Cancelada', '2026-04-03 21:26:00'),
(969, 16, 7, 28, NULL, '2026-04-07', '10:00:00', 'Consulta', 'Perda de peso', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-03-25 00:36:00'),
(970, 16, 9, NULL, 10, '2026-03-06', '13:30:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Trazer receita e medicações em uso.', 'Cancelada', '2026-02-24 15:34:00'),
(971, 16, 8, 28, NULL, '2026-03-05', '17:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-03-04 17:19:00'),
(972, 46, 9, 30, NULL, '2026-04-15', '15:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-04-12 18:14:00'),
(973, 46, 8, NULL, 10, '2026-04-14', '09:30:00', 'Retorno', 'Retorno - Queda de pelo', 'Trazer receita e medicações em uso.', 'Realizada', '2026-04-13 13:38:00'),
(974, 46, 8, NULL, 10, '2026-04-03', '10:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-03-27 17:46:00'),
(975, 25, 7, NULL, 10, '2026-03-23', '11:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-03-21 14:12:00'),
(976, 25, 9, NULL, 10, '2026-03-16', '14:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-03-14 12:42:00'),
(977, 25, 7, NULL, 10, '2026-03-06', '15:00:00', 'Atendimento de rotina', 'Vermifugação', 'Check-up semestral.', 'Realizada', '2026-03-02 15:38:00'),
(978, 45, 9, 29, NULL, '2026-04-11', '09:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-04-02 06:37:00'),
(979, 45, 7, 29, NULL, '2026-03-14', '09:00:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-03-10 15:01:00'),
(980, 45, 7, 29, NULL, '2026-03-09', '14:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-03-05 16:44:00'),
(981, 37, 7, NULL, 10, '2026-03-12', '09:00:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-03-02 13:05:00'),
(982, 47, 9, NULL, 10, '2026-03-26', '14:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-03-16 17:25:00'),
(983, 51, 9, NULL, 10, '2026-03-23', '17:00:00', 'Retorno', 'Retorno - Ferida na pata', NULL, 'Realizada', '2026-03-21 20:08:00'),
(984, 51, 9, NULL, 10, '2026-03-11', '14:00:00', 'Consulta', 'Ferida na pata', NULL, 'Realizada', '2026-03-09 11:17:00'),
(985, 24, 9, NULL, 10, '2026-03-31', '15:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-03-21 14:01:00'),
(986, 24, 8, NULL, 10, '2026-03-30', '15:30:00', 'Vacina', 'Leishmaniose', NULL, 'Realizada', '2026-03-27 21:51:00'),
(987, 24, 8, NULL, 10, '2026-03-07', '11:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Cancelada', '2026-03-06 16:34:00'),
(988, 42, 7, NULL, 10, '2026-04-17', '14:30:00', 'Atendimento de rotina', 'Revisão anual', 'Check-up semestral.', 'Realizada', '2026-04-15 21:52:00'),
(989, 42, 7, NULL, 10, '2026-04-10', '10:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-04-09 05:50:00'),
(990, 42, 8, NULL, 10, '2026-04-06', '13:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-04-02 15:16:00'),
(991, 42, 7, NULL, 10, '2026-03-28', '08:30:00', 'Retorno', 'Retorno - Alergia nos olhos', 'Reavaliação do tratamento.', 'Realizada', '2026-03-18 20:19:00'),
(992, 42, 9, NULL, 10, '2026-03-24', '14:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-03-20 18:04:00'),
(993, 42, 7, NULL, 10, '2026-03-19', '09:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-03-17 13:10:00'),
(1017, 23, 9, NULL, 10, '2026-05-23', '10:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-05-21 21:27:00'),
(1018, 23, 7, 16, NULL, '2026-05-14', '09:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Cancelada', '2026-05-09 19:22:00'),
(1019, 23, 8, NULL, 10, '2026-04-20', '13:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Cancelada', '2026-04-18 16:20:00'),
(1020, 15, 7, 15, NULL, '2026-05-08', '17:30:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-05-06 23:12:00'),
(1021, 48, 8, 31, NULL, '2026-05-28', '16:00:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-05-23 21:03:00'),
(1022, 48, 7, 31, NULL, '2026-05-15', '08:00:00', 'Consulta', 'Perda de peso', NULL, 'Falta', '2026-05-12 18:01:00'),
(1023, 38, 7, 16, NULL, '2026-05-30', '10:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-05-20 12:54:00'),
(1024, 38, 9, NULL, 10, '2026-05-22', '10:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-05-21 18:51:00'),
(1025, 43, 9, 28, NULL, '2026-05-07', '14:00:00', 'Consulta', 'Ferida na pata', NULL, 'Realizada', '2026-05-03 16:21:00'),
(1026, 43, 9, NULL, 10, '2026-05-01', '15:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-04-28 20:30:00'),
(1027, 43, 9, 28, NULL, '2026-04-27', '17:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Falta', '2026-04-13 11:10:00'),
(1028, 50, 7, NULL, 10, '2026-05-19', '10:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-05-18 21:56:00'),
(1029, 50, 7, NULL, 10, '2026-05-07', '14:30:00', 'Vacina', 'Antirrábica', NULL, 'Realizada', '2026-05-02 19:06:00'),
(1030, 50, 9, NULL, 10, '2026-05-02', '11:00:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-04-27 13:11:00'),
(1031, 28, 7, NULL, 10, '2026-04-25', '10:00:00', 'Retorno', 'Retorno - Febre', 'Trazer receita e medicações em uso.', 'Realizada', '2026-04-11 20:26:00'),
(1032, 16, 7, 28, NULL, '2026-05-25', '09:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-05-20 22:00:00'),
(1033, 16, 7, NULL, 10, '2026-05-19', '13:00:00', 'Retorno', 'Retorno - Pulgas e carrapatos', NULL, 'Realizada', '2026-05-16 18:17:00'),
(1034, 16, 7, 28, NULL, '2026-05-13', '13:30:00', 'Vacina', 'Leishmaniose', NULL, 'Realizada', '2026-05-11 22:19:00'),
(1035, 16, 7, NULL, 10, '2026-05-04', '08:00:00', 'Consulta', 'Pulgas e carrapatos', 'Animal agitado; contenção necessária.', 'Realizada', '2026-05-02 11:35:00'),
(1036, 16, 7, NULL, 10, '2026-04-23', '17:00:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Cancelada', '2026-04-23 17:49:00'),
(1037, 40, 7, NULL, 10, '2026-05-13', '17:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-05-08 11:23:00'),
(1038, 46, 7, 30, NULL, '2026-05-21', '09:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-05-18 13:05:00'),
(1039, 46, 9, NULL, 10, '2026-04-28', '08:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Reavaliação do tratamento.', 'Realizada', '2026-04-18 19:58:00'),
(1040, 46, 8, NULL, 10, '2026-04-22', '09:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-04-21 18:49:00'),
(1041, 25, 7, NULL, 10, '2026-06-01', '09:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-05-25 15:02:00'),
(1042, 25, 9, NULL, 10, '2026-05-16', '09:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-05-15 18:24:00'),
(1043, 25, 8, NULL, 10, '2026-04-23', '16:00:00', 'Consulta', 'Bolas de pelo e constipação', NULL, 'Realizada', '2026-04-09 16:08:00'),
(1044, 39, 7, 16, NULL, '2026-05-26', '14:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-05-21 11:27:00'),
(1045, 45, 8, NULL, 10, '2026-06-01', '15:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-05-22 20:30:00'),
(1046, 45, 7, 29, NULL, '2026-05-12', '14:00:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-05-03 00:00:00'),
(1047, 45, 9, NULL, 10, '2026-04-18', '11:00:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-04-16 17:19:00'),
(1048, 36, 8, NULL, 10, '2026-04-29', '13:00:00', 'Atendimento de rotina', 'Revisão anual', 'Check-up semestral.', 'Realizada', '2026-04-22 17:34:00'),
(1049, 51, 9, NULL, 10, '2026-05-30', '09:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-05-20 21:35:00'),
(1050, 51, 8, 32, NULL, '2026-05-27', '17:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-05-22 14:24:00'),
(1051, 44, 8, 29, NULL, '2026-05-18', '15:00:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-05-17 10:38:00'),
(1052, 44, 7, 29, NULL, '2026-05-06', '08:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-05-04 23:50:00'),
(1053, 24, 8, NULL, 10, '2026-05-20', '08:30:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-05-06 17:45:00'),
(1054, 24, 7, NULL, 10, '2026-05-11', '17:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-05-01 18:06:00'),
(1055, 24, 7, NULL, 10, '2026-04-30', '08:00:00', 'Consulta', 'Tosse persistente', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-04-16 15:03:00'),
(1056, 24, 8, 20, NULL, '2026-04-25', '08:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-04-18 23:33:00'),
(1080, 26, 8, 30, NULL, '2026-07-01', '13:00:00', 'Consulta', 'Queda de pelo', NULL, 'Cancelada', '2026-06-24 10:27:00'),
(1081, 23, 9, NULL, 10, '2026-06-17', '09:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-06-03 14:43:00'),
(1082, 23, 9, NULL, 10, '2026-06-06', '11:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', NULL, 'Realizada', '2026-05-30 21:21:00'),
(1083, 15, 7, NULL, 10, '2026-07-03', '16:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Check-up semestral.', 'Realizada', '2026-06-19 13:27:00'),
(1084, 38, 9, 16, NULL, '2026-06-24', '10:00:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-06-22 21:59:00'),
(1085, 38, 7, NULL, 10, '2026-06-08', '09:30:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-05-29 18:33:00'),
(1086, 43, 8, 28, NULL, '2026-06-30', '17:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-06-28 19:14:00'),
(1087, 43, 9, NULL, 10, '2026-06-29', '17:30:00', 'Consulta', 'Claudicação (manca de uma pata)', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-06-27 11:26:00'),
(1088, 43, 8, NULL, 10, '2026-06-17', '08:00:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-06-15 13:07:00'),
(1089, 43, 9, NULL, 10, '2026-06-12', '14:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-06-09 12:17:00'),
(1090, 43, 7, NULL, 10, '2026-06-06', '11:00:00', 'Vacina', 'V10', NULL, 'Realizada', '2026-05-30 17:41:00'),
(1091, 50, 8, 32, NULL, '2026-06-13', '11:30:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-06-12 08:49:00'),
(1092, 28, 8, 32, NULL, '2026-07-01', '14:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-06-27 10:23:00'),
(1093, 28, 7, NULL, 10, '2026-06-18', '16:30:00', 'Retorno', 'Retorno - Ferida na pata', 'Reavaliação do tratamento.', 'Realizada', '2026-06-15 21:40:00'),
(1094, 28, 7, NULL, 10, '2026-06-15', '16:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-06-13 15:01:00'),
(1095, 28, 7, 32, NULL, '2026-06-09', '16:00:00', 'Consulta', 'Ferida na pata', 'Animal agitado; contenção necessária.', 'Realizada', '2026-05-26 12:27:00'),
(1096, 16, 9, NULL, 10, '2026-07-01', '14:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Check-up semestral.', 'Realizada', '2026-06-29 17:17:00'),
(1097, 16, 7, NULL, 10, '2026-06-10', '11:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-06-03 17:50:00'),
(1098, 16, 8, NULL, 10, '2026-06-03', '16:30:00', 'Retorno', 'Retorno - Alergia nos olhos', 'Reavaliação do tratamento.', 'Realizada', '2026-05-30 21:31:00'),
(1099, 40, 7, NULL, 10, '2026-06-11', '09:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-06-04 21:46:00'),
(1100, 46, 8, NULL, 10, '2026-07-04', '08:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-06-29 15:58:00'),
(1101, 25, 8, 29, NULL, '2026-06-19', '15:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Check-up semestral.', 'Realizada', '2026-06-15 18:40:00'),
(1102, 25, 7, 29, NULL, '2026-06-04', '08:30:00', 'Consulta', 'Tosse persistente', NULL, 'Realizada', '2026-05-29 00:39:00'),
(1103, 45, 8, NULL, 10, '2026-06-23', '10:30:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Cancelada', '2026-06-13 18:32:00'),
(1104, 45, 8, NULL, 10, '2026-06-16', '08:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', 'Trazer receita e medicações em uso.', 'Realizada', '2026-06-16 05:12:00'),
(1105, 36, 8, NULL, 10, '2026-07-04', '09:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-07-01 11:10:00'),
(1106, 36, 8, NULL, 10, '2026-06-02', '08:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-05-30 17:33:00'),
(1107, 51, 7, NULL, 10, '2026-06-26', '09:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-06-20 16:24:00');
INSERT INTO `consultas` (`id_consulta`, `id_pet`, `id_funcionario`, `id_cliente_criador`, `id_funcionario_criador`, `data_consulta`, `hora_consulta`, `tipo_atendimento`, `motivo`, `observacoes`, `status`, `data_criacao`) VALUES
(1108, 51, 7, 32, NULL, '2026-06-20', '09:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-06-15 13:04:00'),
(1109, 51, 7, NULL, 10, '2026-06-15', '08:00:00', 'Retorno', 'Retorno - Febre', NULL, 'Realizada', '2026-06-13 19:15:00'),
(1110, 51, 7, NULL, 10, '2026-06-05', '16:00:00', 'Consulta', 'Febre', 'Animal agitado; contenção necessária.', 'Realizada', '2026-05-30 15:02:00'),
(1111, 44, 8, 29, NULL, '2026-06-04', '17:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-05-30 15:26:00'),
(1112, 44, 8, NULL, 10, '2026-06-01', '16:30:00', 'Retorno', 'Retorno - Pulgas e carrapatos', NULL, 'Realizada', '2026-05-30 12:45:00'),
(1113, 27, 7, NULL, 10, '2026-07-03', '09:00:00', 'Consulta', 'Tosse persistente', 'Animal bem-humorado e hidratado na chegada.', 'Realizada', '2026-06-30 05:03:00'),
(1114, 24, 9, 20, NULL, '2026-06-25', '15:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-06-16 00:47:00'),
(1115, 24, 8, 20, NULL, '2026-06-18', '13:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Falta', '2026-06-16 22:46:00'),
(1116, 24, 7, 20, NULL, '2026-06-09', '08:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-06-08 16:22:00'),
(1117, 24, 9, 20, NULL, '2026-06-06', '09:00:00', 'Consulta', 'Claudicação (manca de uma pata)', 'Animal agitado; contenção necessária.', 'Realizada', '2026-06-01 10:16:00'),
(1118, 24, 8, NULL, 10, '2026-06-03', '16:00:00', 'Atendimento de rotina', 'Revisão anual', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-06-01 17:18:00'),
(1119, 49, 7, NULL, 10, '2026-06-24', '11:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-06-19 17:57:00'),
(1143, 26, 7, 30, NULL, '2026-07-04', '11:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-07-02 15:54:00'),
(1144, 48, 9, NULL, 10, '2026-07-30', '10:00:00', 'Vacina', 'Giárdia', 'Vermifugação em dia.', 'Realizada', '2026-07-25 12:34:00'),
(1145, 48, 7, NULL, 10, '2026-07-23', '09:00:00', 'Retorno', 'Retorno - Queda de pelo', 'Trazer receita e medicações em uso.', 'Cancelada', '2026-07-13 19:29:00'),
(1146, 38, 7, NULL, 10, '2026-07-22', '14:00:00', 'Atendimento de rotina', 'Vermifugação', 'Check-up semestral.', 'Realizada', '2026-07-21 18:45:00'),
(1147, 38, 7, NULL, 10, '2026-07-15', '16:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Falta', '2026-07-13 15:23:00'),
(1148, 38, 8, 16, NULL, '2026-07-09', '09:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-07-06 19:50:00'),
(1149, 38, 7, 16, NULL, '2026-07-08', '13:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-06-28 21:16:00'),
(1150, 43, 9, NULL, 10, '2026-07-30', '09:30:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Cancelada', '2026-07-20 14:17:00'),
(1151, 43, 7, NULL, 10, '2026-07-25', '09:30:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-07-24 11:43:00'),
(1152, 41, 8, NULL, 10, '2026-07-15', '16:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-07-11 21:03:00'),
(1153, 28, 9, NULL, 10, '2026-08-04', '08:30:00', 'Consulta', 'Falta de apetite', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-07-25 20:57:00'),
(1154, 28, 8, NULL, 10, '2026-08-03', '13:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-08-01 19:42:00'),
(1155, 16, 7, 28, NULL, '2026-08-07', '13:00:00', 'Consulta', 'Falta de apetite', NULL, 'Cancelada', '2026-08-02 11:37:00'),
(1156, 46, 8, NULL, 10, '2026-07-13', '11:30:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Cancelada', '2026-07-03 16:19:00'),
(1157, 46, 9, NULL, 10, '2026-07-08', '11:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Realizada', '2026-07-04 11:39:00'),
(1158, 25, 8, 29, NULL, '2026-07-18', '10:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-07-04 15:30:00'),
(1159, 39, 7, NULL, 10, '2026-08-08', '09:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Cancelada', '2026-08-06 17:12:00'),
(1160, 39, 9, NULL, 10, '2026-08-07', '09:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-07-24 14:00:00'),
(1161, 39, 7, NULL, 10, '2026-08-04', '16:00:00', 'Retorno', 'Retorno - Alergia nos olhos', 'Trazer receita e medicações em uso.', 'Realizada', '2026-07-28 16:51:00'),
(1162, 39, 7, NULL, 10, '2026-07-25', '10:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-07-22 15:57:00'),
(1163, 45, 8, NULL, 10, '2026-07-17', '08:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-07-07 20:27:00'),
(1164, 37, 9, NULL, 10, '2026-08-06', '13:00:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Realizada', '2026-07-27 11:44:00'),
(1165, 47, 7, NULL, 10, '2026-08-03', '16:30:00', 'Consulta', 'Penas arrepiadas e apatia', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-08-01 17:49:00'),
(1166, 36, 7, 15, NULL, '2026-07-08', '14:30:00', 'Exame', 'Citologia de pele', NULL, 'Falta', '2026-07-07 00:20:00'),
(1167, 51, 9, NULL, 10, '2026-08-01', '10:00:00', 'Consulta', 'Mau hálito e tártaro', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-07-31 12:25:00'),
(1168, 44, 8, NULL, 10, '2026-08-06', '16:00:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Check-up semestral.', 'Realizada', '2026-07-30 20:08:00'),
(1169, 44, 7, NULL, 10, '2026-07-22', '08:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-07-14 14:28:00'),
(1170, 27, 9, NULL, 10, '2026-08-10', '13:30:00', 'Consulta', 'Ferida na pata', NULL, 'Cancelada', '2026-08-08 15:20:00'),
(1171, 27, 7, NULL, 10, '2026-07-25', '08:30:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Realizada', '2026-07-23 17:21:00'),
(1172, 27, 7, NULL, 10, '2026-07-23', '13:30:00', 'Retorno', 'Retorno - Alergia nos olhos', NULL, 'Realizada', '2026-07-20 13:59:00'),
(1173, 27, 9, NULL, 10, '2026-07-18', '09:30:00', 'Atendimento de rotina', 'Vermifugação', 'Tutor deseja orientação sobre ração.', 'Falta', '2026-07-11 21:58:00'),
(1174, 27, 7, NULL, 10, '2026-07-16', '14:00:00', 'Consulta', 'Alergia nos olhos', NULL, 'Realizada', '2026-07-08 18:52:00'),
(1175, 27, 7, NULL, 10, '2026-07-13', '08:00:00', 'Retorno', 'Retorno - Tosse persistente', 'Trazer receita e medicações em uso.', 'Realizada', '2026-07-11 18:01:00'),
(1176, 27, 9, NULL, 10, '2026-07-11', '10:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-06-27 11:18:00'),
(1177, 27, 9, NULL, 10, '2026-07-10', '11:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-07-06 17:21:00'),
(1178, 24, 7, NULL, 10, '2026-07-24', '16:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Trazer receita e medicações em uso.', 'Cancelada', '2026-07-24 13:33:00'),
(1179, 24, 8, NULL, 10, '2026-07-11', '08:00:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-07-09 15:26:00'),
(1180, 24, 9, NULL, 10, '2026-07-08', '15:00:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-07-07 14:18:00'),
(1181, 49, 7, 31, NULL, '2026-07-30', '15:00:00', 'Atendimento de rotina', 'Corte de unhas', 'Check-up semestral.', 'Realizada', '2026-07-16 23:25:00'),
(1182, 49, 7, 31, NULL, '2026-07-29', '08:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Falta', '2026-07-15 23:29:00'),
(1206, 26, 8, NULL, 10, '2026-09-10', '09:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Check-up semestral.', 'Realizada', '2026-09-09 19:12:00'),
(1207, 26, 8, 30, NULL, '2026-09-08', '15:30:00', 'Consulta', 'Queda de pelo', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-09-07 20:36:00'),
(1208, 26, 9, 30, NULL, '2026-09-01', '16:30:00', 'Consulta', 'Dentes crescidos', NULL, 'Realizada', '2026-08-30 20:26:00'),
(1209, 23, 8, NULL, 10, '2026-08-25', '14:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-08-11 14:08:00'),
(1210, 15, 9, NULL, 10, '2026-09-04', '13:00:00', 'Consulta', 'Penas arrepiadas e apatia', NULL, 'Realizada', '2026-09-02 14:39:00'),
(1211, 48, 7, NULL, 10, '2026-09-09', '16:00:00', 'Retorno', 'Retorno - Mau hálito e tártaro', 'Reavaliação do tratamento.', 'Realizada', '2026-09-07 16:35:00'),
(1212, 48, 8, NULL, 10, '2026-09-07', '16:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-08-24 19:18:00'),
(1213, 48, 7, 31, NULL, '2026-08-28', '11:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-08-21 19:56:00'),
(1214, 38, 7, NULL, 10, '2026-08-18', '17:30:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Realizada', '2026-08-11 19:22:00'),
(1215, 38, 7, 16, NULL, '2026-08-15', '11:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-08-11 17:34:00'),
(1216, 50, 9, NULL, 10, '2026-09-08', '10:30:00', 'Atendimento de rotina', 'Vermifugação', 'Tutor deseja orientação sobre ração.', 'Cancelada', '2026-08-25 16:41:00'),
(1217, 41, 8, NULL, 10, '2026-09-01', '17:00:00', 'Retorno', 'Retorno - Falta de apetite', NULL, 'Realizada', '2026-08-27 12:41:00'),
(1218, 41, 9, NULL, 10, '2026-08-12', '15:00:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-08-10 16:35:00'),
(1219, 28, 9, NULL, 10, '2026-08-15', '10:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Reavaliação do tratamento.', 'Realizada', '2026-08-11 02:20:00'),
(1220, 40, 8, NULL, 10, '2026-08-25', '15:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-08-15 20:54:00'),
(1221, 40, 9, NULL, 10, '2026-08-18', '10:00:00', 'Consulta', 'Mau hálito e tártaro', NULL, 'Realizada', '2026-08-17 16:37:00'),
(1222, 46, 9, NULL, 10, '2026-09-04', '10:00:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-09-02 21:33:00'),
(1223, 46, 8, NULL, 10, '2026-08-29', '08:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-08-28 12:28:00'),
(1224, 46, 8, 30, NULL, '2026-08-15', '11:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-08-14 16:28:00'),
(1225, 25, 7, NULL, 10, '2026-09-10', '14:30:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-09-09 15:07:00'),
(1226, 39, 7, 16, NULL, '2026-09-07', '16:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-09-06 18:48:00'),
(1227, 39, 7, NULL, 10, '2026-08-19', '10:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-08-15 18:11:00'),
(1228, 45, 8, 29, NULL, '2026-09-02', '16:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-09-01 10:17:00'),
(1229, 37, 8, NULL, 10, '2026-09-01', '15:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-08-28 12:19:00'),
(1230, 47, 7, NULL, 10, '2026-08-21', '16:00:00', 'Atendimento de rotina', 'Corte de unhas', 'Check-up semestral.', 'Realizada', '2026-08-18 19:07:00'),
(1231, 47, 7, NULL, 10, '2026-08-12', '09:00:00', 'Retorno', 'Retorno - Penas arrepiadas e apatia', 'Trazer receita e medicações em uso.', 'Realizada', '2026-08-01 14:23:00'),
(1232, 36, 7, NULL, 10, '2026-08-21', '09:00:00', 'Retorno', 'Retorno - Falta de apetite', 'Reavaliação do tratamento.', 'Falta', '2026-08-20 15:03:00'),
(1233, 36, 7, 15, NULL, '2026-08-13', '08:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-08-09 23:21:00'),
(1234, 51, 9, NULL, 10, '2026-09-04', '09:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-08-28 15:58:00'),
(1235, 51, 8, NULL, 10, '2026-08-31', '13:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-08-21 21:45:00'),
(1236, 51, 8, 32, NULL, '2026-08-20', '08:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-08-16 10:23:00'),
(1237, 51, 9, NULL, 10, '2026-08-17', '13:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-08-10 19:29:00'),
(1238, 51, 9, NULL, 10, '2026-08-12', '11:30:00', 'Retorno', 'Retorno - Mau hálito e tártaro', NULL, 'Falta', '2026-08-08 21:07:00'),
(1239, 27, 8, NULL, 10, '2026-08-24', '09:00:00', 'Retorno', 'Retorno - Perda de peso', NULL, 'Realizada', '2026-08-22 11:55:00'),
(1240, 24, 8, NULL, 10, '2026-08-27', '17:30:00', 'Retorno', 'Retorno - Vômito e diarreia', 'Reavaliação do tratamento.', 'Realizada', '2026-08-25 20:59:00'),
(1241, 24, 8, NULL, 10, '2026-08-12', '15:30:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-08-10 19:01:00'),
(1242, 49, 9, NULL, 10, '2026-08-26', '08:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-08-22 21:13:00'),
(1243, 49, 7, 31, NULL, '2026-08-11', '09:00:00', 'Atendimento de rotina', 'Corte de unhas', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-08-10 15:16:00'),
(1244, 42, 9, NULL, 10, '2026-08-27', '17:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Falta', '2026-08-27 17:29:00'),
(1245, 42, 9, NULL, 10, '2026-08-15', '11:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-08-05 17:34:00'),
(1269, 23, 8, NULL, 10, '2026-10-17', '09:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Cancelada', '2026-10-15 23:01:00'),
(1270, 15, 9, NULL, 10, '2026-09-19', '08:30:00', 'Retorno', 'Retorno - Penas arrepiadas e apatia', 'Reavaliação do tratamento.', 'Cancelada', '2026-09-18 05:38:00'),
(1271, 48, 9, NULL, 10, '2026-10-06', '13:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-10-02 14:04:00'),
(1272, 38, 9, NULL, 10, '2026-10-01', '17:00:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Cancelada', '2026-09-26 13:13:00'),
(1273, 38, 9, NULL, 10, '2026-09-17', '17:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-09-15 12:45:00'),
(1274, 43, 9, 28, NULL, '2026-10-12', '17:30:00', 'Atendimento de rotina', 'Orientação de alimentação', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-10-05 11:58:00'),
(1275, 50, 8, NULL, 10, '2026-09-26', '10:00:00', 'Retorno', 'Retorno - Queda de pelo', 'Reavaliação do tratamento.', 'Realizada', '2026-09-24 15:10:00'),
(1276, 50, 8, NULL, 10, '2026-09-15', '11:00:00', 'Consulta', 'Queda de pelo', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-12 18:02:00'),
(1277, 41, 8, NULL, 10, '2026-09-24', '09:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Cancelada', '2026-09-10 16:37:00'),
(1278, 28, 8, NULL, 10, '2026-10-15', '10:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-10-15 11:43:00'),
(1279, 28, 8, NULL, 10, '2026-09-26', '08:00:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-09-24 15:50:00'),
(1280, 28, 8, 32, NULL, '2026-09-25', '08:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-09-21 18:16:00'),
(1281, 16, 7, NULL, 10, '2026-09-17', '17:00:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-09-07 17:14:00'),
(1282, 16, 8, NULL, 10, '2026-09-16', '17:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-09-11 15:53:00'),
(1283, 40, 9, NULL, 10, '2026-10-12', '16:30:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Check-up semestral.', 'Realizada', '2026-10-10 16:29:00'),
(1284, 40, 8, NULL, 10, '2026-10-08', '16:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-10-06 15:10:00'),
(1285, 46, 9, NULL, 10, '2026-10-12', '09:00:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-10-09 11:26:00'),
(1286, 46, 7, 30, NULL, '2026-09-12', '11:00:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-09-11 15:12:00'),
(1287, 25, 8, NULL, 10, '2026-09-18', '17:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Cancelada', '2026-09-16 15:52:00'),
(1288, 39, 9, NULL, 10, '2026-10-06', '14:30:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-10-03 15:20:00'),
(1289, 39, 8, NULL, 10, '2026-09-28', '08:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-09-23 16:35:00'),
(1290, 39, 7, NULL, 10, '2026-09-25', '17:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Falta', '2026-09-23 17:25:00'),
(1291, 45, 9, 29, NULL, '2026-09-18', '09:30:00', 'Consulta', 'Ferida na pata', 'Tutor solicita orçamento de exames complementares.', 'Realizada', '2026-09-13 11:49:00'),
(1292, 45, 8, NULL, 10, '2026-09-16', '14:00:00', 'Exame', 'Teste rápido FIV/FeLV', NULL, 'Realizada', '2026-09-15 16:08:00'),
(1293, 37, 8, NULL, 10, '2026-10-01', '08:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-09-29 20:51:00'),
(1294, 37, 7, 15, NULL, '2026-09-11', '09:30:00', 'Atendimento de rotina', 'Revisão anual', 'Check-up semestral.', 'Realizada', '2026-09-09 06:50:00'),
(1295, 51, 7, NULL, 10, '2026-10-08', '13:00:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', 'Check-up semestral.', 'Realizada', '2026-10-05 12:52:00'),
(1296, 51, 9, NULL, 10, '2026-09-12', '09:00:00', 'Retorno', 'Retorno - Perda de peso', NULL, 'Realizada', '2026-09-07 17:39:00'),
(1297, 44, 7, NULL, 10, '2026-10-08', '09:30:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Realizada', '2026-10-06 14:04:00'),
(1298, 44, 9, 29, NULL, '2026-10-01', '11:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Falta', '2026-10-01 10:15:00'),
(1299, 44, 9, NULL, 10, '2026-09-30', '08:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-09-16 16:18:00'),
(1300, 44, 7, NULL, 10, '2026-09-22', '16:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-09-21 18:52:00'),
(1301, 44, 8, NULL, 10, '2026-09-12', '11:00:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-09-09 15:51:00'),
(1302, 27, 7, 31, NULL, '2026-10-09', '10:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Cancelada', '2026-10-02 14:12:00'),
(1303, 27, 7, 31, NULL, '2026-09-23', '14:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Cancelada', '2026-09-21 12:59:00'),
(1304, 27, 7, NULL, 10, '2026-09-21', '15:30:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-09-18 21:15:00'),
(1305, 24, 8, NULL, 10, '2026-10-08', '14:30:00', 'Retorno', 'Retorno - Febre', 'Trazer receita e medicações em uso.', 'Realizada', '2026-10-06 18:27:00'),
(1306, 24, 8, NULL, 10, '2026-10-05', '14:00:00', 'Atendimento de rotina', 'Vermifugação', 'Check-up semestral.', 'Falta', '2026-10-03 15:09:00'),
(1307, 24, 8, NULL, 10, '2026-09-22', '08:00:00', 'Consulta', 'Febre', NULL, 'Realizada', '2026-09-19 11:28:00'),
(1308, 49, 9, NULL, 10, '2026-10-05', '17:30:00', 'Atendimento de rotina', 'Avaliação de peso e nutrição', NULL, 'Realizada', '2026-09-25 16:45:00'),
(1332, 23, 9, NULL, 10, '2026-11-02', '09:30:00', 'Exame', 'Eletrocardiograma', NULL, 'Falta', '2026-10-31 20:22:00'),
(1333, 23, 9, NULL, 10, '2026-10-29', '17:00:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-10-24 11:19:00'),
(1334, 23, 7, NULL, 10, '2026-10-19', '10:00:00', 'Atendimento de rotina', 'Avaliação odontológica', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-10-17 02:07:00'),
(1335, 15, 7, NULL, 11, '2026-11-10', '16:30:00', 'Retorno', 'Retorno - Falta de apetite', NULL, 'Realizada', '2026-11-07 11:57:00'),
(1336, 15, 7, NULL, 10, '2026-10-26', '16:30:00', 'Consulta', 'Falta de apetite', NULL, 'Realizada', '2026-10-24 11:53:00'),
(1337, 48, 7, 31, NULL, '2026-10-24', '09:30:00', 'Exame', 'Eletrocardiograma', NULL, 'Realizada', '2026-10-22 00:08:00'),
(1338, 38, 7, NULL, 10, '2026-11-12', '16:30:00', 'Atendimento de rotina', 'Corte de unhas e limpeza de ouvidos', NULL, 'Realizada', '2026-11-07 12:39:00'),
(1339, 38, 7, 16, NULL, '2026-11-09', '10:30:00', 'Exame', 'Radiografia de quadril', NULL, 'Realizada', '2026-11-02 21:37:00'),
(1340, 38, 8, NULL, 10, '2026-11-06', '16:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Cancelada', '2026-11-03 15:24:00'),
(1341, 38, 8, NULL, 11, '2026-10-24', '09:30:00', 'Exame', 'Hemograma', 'Jejum de 8 horas.', 'Realizada', '2026-10-23 21:52:00'),
(1342, 43, 7, 28, NULL, '2026-11-05', '17:00:00', 'Exame', 'Citologia de pele', NULL, 'Realizada', '2026-11-05 16:23:00'),
(1343, 50, 9, 32, NULL, '2026-10-22', '09:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-10-18 16:32:00'),
(1344, 28, 8, NULL, 10, '2026-11-03', '15:30:00', 'Retorno', 'Retorno - Queda de pelo', NULL, 'Cancelada', '2026-10-27 13:19:00'),
(1345, 28, 9, NULL, 10, '2026-10-22', '14:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-10-18 21:29:00'),
(1346, 28, 8, NULL, 10, '2026-10-19', '08:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-10-17 18:44:00'),
(1347, 16, 7, NULL, 11, '2026-11-03', '14:30:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Falta', '2026-10-29 20:43:00'),
(1348, 16, 8, NULL, 11, '2026-10-28', '17:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-10-24 20:17:00'),
(1349, 16, 7, NULL, 10, '2026-10-19', '15:00:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-10-15 18:15:00'),
(1350, 40, 7, NULL, 11, '2026-11-10', '09:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-11-09 14:02:00'),
(1351, 40, 8, NULL, 10, '2026-10-22', '17:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Falta', '2026-10-22 18:34:00'),
(1352, 46, 7, 30, NULL, '2026-10-28', '15:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Falta', '2026-10-27 17:59:00'),
(1353, 46, 7, NULL, 10, '2026-10-24', '10:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-10-23 20:02:00'),
(1354, 46, 8, 30, NULL, '2026-10-23', '15:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Cancelada', '2026-10-23 13:31:00'),
(1355, 25, 7, NULL, 11, '2026-11-09', '11:30:00', 'Consulta', 'Pulgas e carrapatos', NULL, 'Realizada', '2026-11-07 16:38:00'),
(1356, 25, 8, 29, NULL, '2026-11-02', '11:30:00', 'Consulta', 'Alergia nos olhos', 'Tutor relata início dos sintomas há 3 dias.', 'Realizada', '2026-10-26 11:23:00'),
(1357, 25, 8, NULL, 11, '2026-10-30', '10:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-10-28 14:23:00'),
(1358, 25, 7, NULL, 11, '2026-10-26', '11:30:00', 'Atendimento de rotina', 'Revisão anual', 'Check-up semestral.', 'Realizada', '2026-10-26 12:52:00'),
(1359, 39, 7, NULL, 10, '2026-11-09', '15:30:00', 'Exame', 'Ultrassonografia abdominal', 'Jejum de 8 horas.', 'Realizada', '2026-11-09 16:08:00'),
(1360, 47, 7, NULL, 10, '2026-11-10', '17:30:00', 'Consulta', 'Penas arrepiadas e apatia', NULL, 'Realizada', '2026-11-10 18:27:00'),
(1361, 51, 7, NULL, 11, '2026-11-12', '13:30:00', 'Exame', 'Urinálise', 'Trazer amostra de urina em frasco fornecido pela clínica.', 'Realizada', '2026-11-08 06:29:00'),
(1362, 44, 9, NULL, 10, '2026-11-09', '10:30:00', 'Atendimento de rotina', 'Vermifugação', 'Check-up semestral.', 'Realizada', '2026-11-07 13:00:00'),
(1363, 44, 9, NULL, 10, '2026-10-23', '17:30:00', 'Atendimento de rotina', 'Revisão anual', 'Tutor deseja orientação sobre ração.', 'Realizada', '2026-10-22 20:36:00'),
(1364, 27, 8, NULL, 11, '2026-11-02', '08:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Realizada', '2026-10-28 19:18:00'),
(1365, 27, 7, NULL, 10, '2026-10-29', '16:00:00', 'Retorno', 'Retorno - Vômito e diarreia', NULL, 'Realizada', '2026-10-27 21:40:00'),
(1366, 27, 7, NULL, 10, '2026-10-19', '09:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-10-17 18:53:00'),
(1367, 24, 8, 20, NULL, '2026-11-05', '17:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Cancelada', '2026-10-30 00:19:00'),
(1368, 42, 7, NULL, 10, '2026-11-13', '14:30:00', 'Atendimento de rotina', 'Aplicação de antiparasitário', NULL, 'Realizada', '2026-11-10 12:11:00'),
(1369, 42, 9, NULL, 11, '2026-11-10', '14:00:00', 'Retorno', 'Retorno - Claudicação (manca de uma pata)', NULL, 'Cancelada', '2026-11-06 11:19:00'),
(1370, 42, 9, NULL, 10, '2026-11-02', '16:30:00', 'Consulta', 'Claudicação (manca de uma pata)', NULL, 'Realizada', '2026-10-31 13:48:00'),
(1371, 42, 8, NULL, 10, '2026-10-19', '15:00:00', 'Atendimento de rotina', 'Vermifugação', NULL, 'Cancelada', '2026-10-18 02:11:00'),
(1395, 26, 7, NULL, 10, '2026-12-08', '13:30:00', 'Consulta', 'Perda de peso', 'Trazer exames anteriores, se houver.', 'Agendada', '2026-11-27 20:13:00'),
(1396, 23, 7, 16, NULL, '2026-11-27', '13:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Falta', '2026-11-26 15:47:00'),
(1397, 23, 8, 16, NULL, '2026-11-25', '08:00:00', 'Consulta', 'Perda de peso', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-11-20 20:08:00'),
(1398, 23, 7, NULL, 10, '2026-11-24', '13:30:00', 'Exame', 'Raio-X de tórax', NULL, 'Realizada', '2026-11-23 16:10:00'),
(1399, 23, 8, NULL, 10, '2026-11-23', '13:00:00', 'Consulta', 'Queda de pelo', NULL, 'Realizada', '2026-11-13 03:47:00'),
(1400, 23, 7, NULL, 11, '2026-11-19', '16:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-11-05 18:21:00'),
(1401, 23, 8, NULL, 11, '2026-11-17', '10:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Falta', '2026-11-14 14:45:00'),
(1402, 48, 7, 31, NULL, '2026-12-08', '10:30:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Agendada', '2026-11-26 22:08:00'),
(1403, 38, 7, NULL, 11, '2026-11-19', '08:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-11-14 13:22:00'),
(1404, 50, 8, NULL, 11, '2026-11-30', '09:30:00', 'Retorno', 'Retorno - Dor no ouvido', NULL, 'Confirmada', '2026-11-28 17:17:00'),
(1405, 50, 8, 32, NULL, '2026-11-16', '16:30:00', 'Consulta', 'Dor no ouvido', NULL, 'Realizada', '2026-11-15 21:49:00'),
(1406, 50, 8, NULL, 10, '2026-11-14', '10:30:00', 'Retorno', 'Retorno - Coceira e vermelhidão na pele', 'Trazer receita e medicações em uso.', 'Realizada', '2026-11-11 21:21:00'),
(1407, 28, 9, NULL, 10, '2026-11-19', '10:00:00', 'Atendimento de rotina', 'Avaliação odontológica', NULL, 'Cancelada', '2026-11-14 11:15:00'),
(1408, 16, 7, NULL, 11, '2026-12-09', '10:00:00', 'Retorno', 'Retorno - Vômito e diarreia', 'Reavaliação do tratamento.', 'Agendada', '2026-11-25 18:34:00'),
(1409, 16, 9, NULL, 10, '2026-12-07', '17:00:00', 'Exame', 'Raio-X de tórax', NULL, 'Agendada', '2026-11-19 05:33:00'),
(1410, 16, 7, NULL, 10, '2026-11-27', '11:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Realizada', '2026-11-17 15:04:00'),
(1411, 16, 7, NULL, 11, '2026-11-26', '11:30:00', 'Atendimento de rotina', 'Check-up geral', NULL, 'Realizada', '2026-11-12 11:04:00'),
(1412, 40, 7, NULL, 11, '2026-11-16', '13:00:00', 'Atendimento de rotina', 'Revisão anual', 'Check-up semestral.', 'Cancelada', '2026-11-14 13:33:00'),
(1413, 39, 7, NULL, 11, '2026-12-07', '08:00:00', 'Consulta', 'Ferida na pata', 'Tutor solicita orçamento de exames complementares.', 'Confirmada', '2026-11-25 02:38:00'),
(1414, 39, 8, 16, NULL, '2026-11-23', '08:30:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Realizada', '2026-11-09 16:33:00'),
(1415, 45, 7, NULL, 10, '2026-11-30', '09:30:00', 'Retorno', 'Retorno - Perda de peso', NULL, 'Agendada', '2026-11-19 06:42:00'),
(1416, 45, 7, NULL, 10, '2026-11-18', '17:00:00', 'Consulta', 'Perda de peso', NULL, 'Realizada', '2026-11-16 21:59:00'),
(1417, 51, 9, 32, NULL, '2026-12-10', '15:00:00', 'Consulta', 'Vômito e diarreia', NULL, 'Agendada', '2026-11-28 17:51:00'),
(1418, 51, 8, 32, NULL, '2026-11-30', '14:30:00', 'Consulta', 'Alergia nos olhos', NULL, 'Agendada', '2026-11-28 16:39:00'),
(1419, 44, 9, 29, NULL, '2026-12-09', '08:30:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Confirmada', '2026-11-18 12:44:00'),
(1420, 44, 8, NULL, 10, '2026-12-04', '10:00:00', 'Consulta', 'Dor no ouvido', NULL, 'Agendada', '2026-11-26 18:20:00'),
(1421, 44, 9, NULL, 10, '2026-11-13', '14:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Realizada', '2026-11-11 15:41:00'),
(1422, 27, 7, NULL, 10, '2026-11-30', '17:00:00', 'Consulta', 'Mau hálito e tártaro', 'Trazer exames anteriores, se houver.', 'Agendada', '2026-11-21 10:44:00'),
(1423, 27, 9, NULL, 10, '2026-11-23', '14:00:00', 'Exame', 'Parasitológico de fezes', 'Trazer amostra de fezes fresca.', 'Realizada', '2026-11-09 12:57:00'),
(1424, 24, 8, NULL, 10, '2026-12-04', '10:30:00', 'Exame', 'Bioquímico renal e hepático', 'Jejum de 8 horas.', 'Agendada', '2026-11-28 18:11:00'),
(1425, 24, 9, NULL, 10, '2026-11-30', '11:00:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Confirmada', '2026-11-27 12:20:00'),
(1426, 49, 7, NULL, 10, '2026-11-26', '11:00:00', 'Retorno', 'Retorno - Espirros e secreção nasal', NULL, 'Realizada', '2026-11-24 21:45:00'),
(1427, 49, 7, 31, NULL, '2026-11-18', '15:30:00', 'Consulta', 'Espirros e secreção nasal', 'Trazer exames anteriores, se houver.', 'Realizada', '2026-11-18 15:44:00'),
(1428, 42, 8, NULL, 10, '2026-12-04', '09:00:00', 'Atendimento de rotina', 'Revisão anual', NULL, 'Agendada', '2026-11-27 15:02:00'),
(1429, 42, 7, NULL, 11, '2026-12-03', '17:30:00', 'Atendimento de rotina', 'Orientação de alimentação', NULL, 'Agendada', '2026-11-26 21:35:00'),
(1430, 42, 8, NULL, 10, '2026-12-02', '08:00:00', 'Consulta', 'Coceira e vermelhidão na pele', NULL, 'Agendada', '2026-11-28 12:59:00'),
(1431, 42, 9, NULL, 10, '2026-12-01', '15:00:00', 'Exame', 'Radiografia de quadril', NULL, 'Agendada', '2026-11-28 21:49:00'),
(1432, 37, 7, 15, NULL, '2026-12-01', '11:30:00', 'Vacina', 'V8', NULL, 'Agendada', '2026-12-01 00:01:18'),
(1433, 15, 7, 15, NULL, '2026-12-03', '13:30:00', 'Consulta', 'Corte De Asas', NULL, 'Agendada', '2026-12-01 00:01:42'),
(1434, 44, 7, NULL, 10, '2026-12-01', '16:00:00', 'Exame', 'Hemograma', NULL, 'Agendada', '2026-12-01 11:30:10'),
(1435, 37, 7, 15, NULL, '2026-12-01', '14:30:00', 'Vacina', 'V8', NULL, 'Agendada', '2026-12-01 15:18:30');

-- --------------------------------------------------------

--
-- Estrutura para tabela `exames`
--

CREATE TABLE `exames` (
  `id_exame` int(11) NOT NULL,
  `id_pet` int(11) NOT NULL,
  `id_consulta` int(11) DEFAULT NULL,
  `id_funcionario` int(11) DEFAULT NULL,
  `nome_exame` varchar(150) NOT NULL,
  `data_exame` datetime DEFAULT NULL,
  `resultado` text DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `arquivo` varchar(255) DEFAULT NULL,
  `status` enum('Solicitado','Agendado','Realizado','Cancelado') NOT NULL DEFAULT 'Solicitado',
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `exames`
--

INSERT INTO `exames` (`id_exame`, `id_pet`, `id_consulta`, `id_funcionario`, `nome_exame`, `data_exame`, `resultado`, `observacoes`, `arquivo`, `status`, `data_cadastro`) VALUES
(1, 16, 36, 7, 'Hemograma', '2026-10-26 00:00:00', NULL, NULL, NULL, 'Realizado', '2026-10-27 00:20:08'),
(2, 15, 357, 7, 'Raio-X de tórax', '2026-05-19 11:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-05-15 21:24:03'),
(3, 16, 359, 8, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-26 18:30:00'),
(4, 16, 739, 8, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-05 15:00:00'),
(5, 23, 294, 7, 'Radiografia de quadril', NULL, NULL, NULL, NULL, 'Solicitado', '2026-05-07 11:12:03'),
(6, 23, 483, 7, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-07-07 16:30:00'),
(7, 23, 485, 9, 'Parasitológico de fezes', '2026-06-23 11:30:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-06-09 19:05:03'),
(8, 23, 741, 7, 'Urinálise', '2026-09-07 16:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-08-28 14:07:03'),
(9, 24, 46, 8, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-01-10 14:00:00'),
(10, 24, 615, 8, 'Parasitológico de fezes', '2026-08-15 09:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-08-13 12:32:03'),
(11, 24, 863, 7, 'Ultrassonografia abdominal', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-10-07 18:30:00'),
(12, 25, 49, 7, 'Urinálise', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-01-16 17:30:00'),
(13, 25, 169, 8, 'Hemograma', '2026-03-10 16:00:00', 'Leve leucocitose; correlacionar com o quadro clínico.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-03-08 17:19:03'),
(14, 25, 362, 8, 'Raio-X de tórax', '2026-05-22 11:30:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-05-18 18:50:03'),
(15, 25, 363, 8, 'Parasitológico de fezes', '2026-05-19 09:30:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-05-16 12:22:03'),
(16, 25, 551, 9, 'Teste rápido FIV/FeLV', '2026-07-25 11:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-07-18 20:32:03'),
(17, 25, 803, 8, 'Bioquímico renal e hepático', '2026-10-01 13:00:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-28 16:52:03'),
(18, 25, 864, 9, 'Ultrassonografia abdominal', '2026-10-14 17:30:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-10-01 00:21:03'),
(19, 26, 746, 7, 'Parasitológico de fezes', '2026-09-09 08:30:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-09-06 15:56:03'),
(20, 26, 806, 7, 'Raio-X de tórax', '2026-09-26 11:30:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-09-24 18:26:03'),
(21, 27, 171, 8, 'Parasitológico de fezes', NULL, NULL, 'Trazer amostra de fezes fresca.', NULL, 'Solicitado', '2026-03-14 21:49:03'),
(22, 27, 172, 8, 'Hemograma', '2026-03-12 13:30:00', 'Leve leucocitose; correlacionar com o quadro clínico.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-03-06 00:34:03'),
(23, 27, 238, 8, 'Raio-X de tórax', '2026-04-13 08:30:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-04-11 13:49:03'),
(24, 27, 365, 8, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-14 12:30:00'),
(25, 27, 429, 8, 'Eletrocardiograma', '2026-06-10 17:00:00', NULL, NULL, NULL, 'Cancelado', '2026-06-09 15:42:03'),
(26, 27, 489, 9, 'Ultrassonografia abdominal', '2026-07-01 11:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-06-17 15:06:03'),
(27, 27, 490, 9, 'Bioquímico renal e hepático', '2026-06-26 09:00:00', 'ALT discretamente elevada; reavaliar em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-06-24 12:29:03'),
(28, 28, 181, 7, 'Citologia de pele', '2026-03-13 10:00:00', 'Discreta inflamação, sem fungos.', NULL, NULL, 'Realizado', '2026-03-10 00:43:03'),
(29, 28, 244, 8, 'Eletrocardiograma', NULL, NULL, NULL, NULL, 'Solicitado', '2026-04-15 11:06:03'),
(30, 28, 246, 9, 'Urinálise', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-04-06 20:00:00'),
(31, 28, 247, 8, 'Ultrassonografia abdominal', '2026-04-01 09:30:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-03-31 14:56:03'),
(32, 28, 302, 7, 'Parasitológico de fezes', '2026-04-22 16:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-04-18 18:48:03'),
(33, 28, 555, 7, 'Raio-X de tórax', '2026-07-10 17:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-07-06 12:27:03'),
(34, 28, 621, 8, 'Ultrassonografia abdominal', '2026-08-07 14:00:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-06 10:15:03'),
(35, 28, 869, 8, 'Parasitológico de fezes', '2026-10-09 11:00:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-10-07 13:11:03'),
(36, 36, 51, 9, 'Urinálise', '2026-01-15 11:00:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-01-12 20:44:03'),
(37, 36, 304, 8, 'Radiografia de quadril', '2026-05-01 16:30:00', 'Leve incongruência articular; acompanhar.', NULL, NULL, 'Realizado', '2026-04-30 17:29:03'),
(38, 36, 366, 8, 'Bioquímico renal e hepático', '2026-05-30 08:30:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-05-23 15:07:03'),
(39, 36, 680, 8, 'Radiografia de quadril', '2026-08-31 17:00:00', 'Articulações coxofemorais sem sinais de displasia.', NULL, NULL, 'Realizado', '2026-08-24 19:15:03'),
(40, 36, 681, 7, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-08-29 13:00:00'),
(41, 36, 682, 7, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-08-27 19:30:00'),
(42, 36, 750, 8, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-17 19:30:00'),
(43, 36, 813, 7, 'Ultrassonografia abdominal', '2026-10-02 11:00:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-29 14:12:03'),
(44, 36, 871, 8, 'Parasitológico de fezes', '2026-10-14 10:30:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-10-03 15:58:03'),
(45, 37, 52, 9, 'Raio-X de tórax', '2026-01-23 17:30:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-01-22 20:03:03'),
(46, 37, 54, 7, 'Urinálise', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-01-05 16:30:00'),
(47, 37, 250, 7, 'Teste rápido FIV/FeLV', '2026-04-10 15:30:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-04-04 18:45:03'),
(48, 37, 369, 9, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-21 16:30:00'),
(49, 37, 433, 8, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-06-11 15:00:00'),
(50, 37, 558, 9, 'Ultrassonografia abdominal', '2026-07-10 08:00:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-07-07 13:04:03'),
(51, 37, 817, 7, 'Teste rápido FIV/FeLV', '2026-09-24 14:30:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-09-14 14:22:03'),
(52, 38, 118, 7, 'Urinálise', '2026-03-02 13:30:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-02-28 14:04:03'),
(53, 38, 434, 8, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-06-19 13:30:00'),
(54, 38, 436, 9, 'Radiografia de quadril', '2026-06-06 10:30:00', 'Leve incongruência articular; acompanhar.', NULL, NULL, 'Realizado', '2026-06-04 12:40:03'),
(55, 38, 493, 8, 'Raio-X de tórax', '2026-07-06 14:00:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-07-01 15:47:03'),
(56, 39, 122, 7, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-03-04 17:00:00'),
(57, 39, 187, 8, 'Teste rápido FIV/FeLV', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-03-10 21:00:00'),
(58, 39, 627, 8, 'Parasitológico de fezes', '2026-08-05 11:30:00', NULL, 'Trazer amostra de fezes fresca.', NULL, 'Cancelado', '2026-08-01 16:52:03'),
(59, 39, 755, 7, 'Urinálise', '2026-09-10 15:00:00', NULL, 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Cancelado', '2026-09-09 12:58:03'),
(60, 39, 756, 7, 'Ultrassonografia abdominal', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-09 18:00:00'),
(61, 39, 876, 9, 'Hemograma', '2026-10-05 16:00:00', 'Sem alterações significativas.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-28 13:13:03'),
(62, 40, 189, 7, 'Hemograma', '2026-03-21 08:00:00', 'Discreta anemia; novo exame em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-03-19 17:49:03'),
(63, 40, 309, 8, 'Bioquímico renal e hepático', '2026-04-29 10:00:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-04-27 17:20:03'),
(64, 40, 310, 7, 'Raio-X de tórax', '2026-04-27 17:30:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-04-23 11:54:03'),
(65, 40, 373, 8, 'Parasitológico de fezes', '2026-05-21 15:00:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-05-20 17:42:03'),
(66, 40, 440, 9, 'Urinálise', '2026-06-17 14:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-06-14 19:38:03'),
(67, 40, 499, 7, 'Teste rápido FIV/FeLV', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-06-30 20:30:00'),
(68, 40, 563, 8, 'Hemograma', '2026-07-27 14:00:00', 'Sem alterações significativas.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-07-25 14:34:03'),
(69, 40, 757, 9, 'Ultrassonografia abdominal', '2026-09-14 09:30:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-09 19:17:03'),
(70, 41, 631, 7, 'Parasitológico de fezes', '2026-08-13 13:30:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-08-12 21:09:03'),
(71, 41, 692, 9, 'Raio-X de tórax', '2026-08-26 11:00:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-08-24 12:08:03'),
(72, 42, 190, 9, 'Eletrocardiograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-03-09 16:30:00'),
(73, 42, 311, 7, 'Raio-X de tórax', '2026-05-09 10:00:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-05-05 11:22:03'),
(74, 42, 379, 7, 'Radiografia de quadril', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-15 13:30:00'),
(75, 42, 441, 8, 'Parasitológico de fezes', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-06-17 14:30:00'),
(76, 42, 632, 9, 'Ultrassonografia abdominal', '2026-08-08 08:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-05 11:08:03'),
(77, 43, 502, 9, 'Citologia de pele', '2026-06-23 13:00:00', 'Proliferação bacteriana; tratamento tópico indicado.', NULL, NULL, 'Realizado', '2026-06-19 20:40:03'),
(78, 43, 633, 7, 'Raio-X de tórax', '2026-08-06 16:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-08-01 23:14:03'),
(79, 43, 699, 8, 'Parasitológico de fezes', '2026-08-20 09:00:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-08-13 15:58:03'),
(80, 44, 60, 8, 'Hemograma', '2026-01-13 13:00:00', 'Sem alterações significativas.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-01-10 14:12:03'),
(81, 44, 62, 7, 'Parasitológico de fezes', '2026-01-05 08:00:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-01-04 21:05:03'),
(82, 44, 192, 7, 'Urinálise', '2026-03-23 15:00:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-03-18 19:11:03'),
(83, 44, 193, 8, 'Ultrassonografia abdominal', '2026-03-19 08:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-03-18 21:13:03'),
(84, 44, 503, 7, 'Raio-X de tórax', '2026-07-04 10:30:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-06-29 16:50:03'),
(85, 44, 504, 9, 'Teste rápido FIV/FeLV', '2026-07-03 13:30:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-06-30 15:21:03'),
(86, 44, 637, 9, 'Ultrassonografia abdominal', '2026-08-10 09:30:00', NULL, 'Jejum de 8 horas.', NULL, 'Cancelado', '2026-08-07 20:00:03'),
(87, 45, 63, 8, 'Teste rápido FIV/FeLV', '2026-02-05 09:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-02-03 13:56:03'),
(88, 45, 317, 9, 'Parasitológico de fezes', '2026-05-02 10:00:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-05-01 21:36:03'),
(89, 45, 380, 7, 'Urinálise', '2026-05-23 08:30:00', NULL, 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Cancelado', '2026-05-22 10:28:03'),
(90, 45, 445, 8, 'Ultrassonografia abdominal', '2026-06-22 17:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-06-17 13:37:03'),
(91, 45, 446, 8, 'Bioquímico renal e hepático', '2026-06-17 11:30:00', 'ALT discretamente elevada; reavaliar em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-06-12 12:40:03'),
(92, 45, 767, 7, 'Hemograma', '2026-09-07 15:00:00', 'Discreta anemia; novo exame em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-07 13:55:03'),
(93, 45, 827, 8, 'Urinálise', '2026-10-02 17:30:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-09-26 16:16:03'),
(94, 45, 829, 8, 'Raio-X de tórax', '2026-09-19 10:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-09-12 21:44:03'),
(95, 46, 64, 9, 'Urinálise', '2026-02-04 13:00:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-01-24 11:11:03'),
(96, 46, 260, 8, 'Eletrocardiograma', '2026-04-08 11:00:00', 'Ritmo sinusal, sem arritmias.', NULL, NULL, 'Realizado', '2026-03-25 10:58:03'),
(97, 46, 382, 7, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-30 15:00:00'),
(98, 46, 384, 9, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-28 13:00:00'),
(99, 46, 573, 9, 'Hemograma', NULL, NULL, 'Jejum de 8 horas.', NULL, 'Solicitado', '2026-07-22 16:38:03'),
(100, 46, 643, 7, 'Eletrocardiograma', '2026-08-06 13:00:00', NULL, NULL, NULL, 'Cancelado', '2026-08-04 17:20:03'),
(101, 46, 703, 8, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-01 21:00:00'),
(102, 46, 830, 9, 'Parasitológico de fezes', '2026-09-29 17:30:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-09-26 12:27:03'),
(103, 46, 880, 8, 'Ultrassonografia abdominal', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-10-08 14:00:00'),
(104, 47, 390, 9, 'Parasitológico de fezes', '2026-05-15 08:30:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-05-13 15:35:03'),
(105, 47, 452, 7, 'Hemograma', '2026-06-12 16:00:00', 'Sem alterações significativas.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-06-11 17:15:03'),
(106, 47, 512, 9, 'Raio-X de tórax', NULL, NULL, NULL, NULL, 'Solicitado', '2026-06-23 17:59:03'),
(107, 48, 70, 7, 'Ultrassonografia abdominal', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-02-05 14:30:00'),
(108, 48, 71, 8, 'Parasitológico de fezes', '2026-01-02 08:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2025-12-19 19:33:03'),
(109, 48, 197, 7, 'Bioquímico renal e hepático', '2026-03-25 14:30:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-03-20 11:24:03'),
(110, 48, 325, 8, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-04-20 17:00:00'),
(111, 48, 515, 9, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-06-24 12:30:00'),
(112, 48, 577, 9, 'Radiografia de quadril', NULL, NULL, NULL, NULL, 'Solicitado', '2026-07-06 21:34:03'),
(113, 48, 705, 8, 'Urinálise', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-02 14:00:00'),
(114, 48, 706, 8, 'Hemograma', '2026-08-22 08:00:00', 'Leve leucocitose; correlacionar com o quadro clínico.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-20 11:41:03'),
(115, 49, 201, 9, 'Parasitológico de fezes', '2026-03-24 17:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-03-23 22:15:03'),
(116, 49, 204, 7, 'Raio-X de tórax', '2026-03-10 13:00:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-02-24 20:15:03'),
(117, 49, 645, 9, 'Raio-X de tórax', NULL, NULL, NULL, NULL, 'Solicitado', '2026-08-08 18:38:03'),
(118, 50, 76, 7, 'Radiografia de quadril', '2026-01-28 08:00:00', 'Articulações coxofemorais sem sinais de displasia.', NULL, NULL, 'Realizado', '2026-01-27 11:58:03'),
(119, 50, 264, 9, 'Ultrassonografia abdominal', '2026-04-15 17:00:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-04-11 18:47:03'),
(120, 50, 266, 8, 'Parasitológico de fezes', '2026-04-06 11:30:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-04-04 16:13:03'),
(121, 50, 394, 7, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-21 14:30:00'),
(122, 50, 458, 7, 'Bioquímico renal e hepático', '2026-06-03 11:30:00', 'ALT discretamente elevada; reavaliar em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-05-27 22:07:03'),
(123, 50, 773, 8, 'Ultrassonografia abdominal', '2026-09-14 11:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-04 13:10:03'),
(124, 50, 836, 7, 'Urinálise', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-22 17:30:00'),
(125, 51, 79, 9, 'Parasitológico de fezes', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-02-02 11:30:00'),
(126, 51, 80, 9, 'Teste rápido FIV/FeLV', '2026-01-28 15:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-01-27 14:45:03'),
(127, 51, 206, 7, 'Ultrassonografia abdominal', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-03-28 13:00:00'),
(128, 51, 267, 7, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-04-14 16:30:00'),
(129, 51, 709, 9, 'Urinálise', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-03 16:30:00'),
(130, 51, 710, 7, 'Hemograma', NULL, NULL, 'Jejum de 8 horas.', NULL, 'Solicitado', '2026-08-14 12:56:03'),
(257, 23, 891, 8, 'Ultrassonografia abdominal', '2026-01-01 14:30:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2025-12-29 17:35:03'),
(258, 27, 924, 8, 'Eletrocardiograma', '2026-01-05 09:00:00', 'Arritmia sinusal respiratória fisiológica.', NULL, NULL, 'Realizado', '2025-12-29 14:11:03'),
(259, 15, 892, 9, 'Raio-X de tórax', '2026-01-12 10:00:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-01-10 17:55:03'),
(260, 27, 923, 8, 'Urinálise', '2026-01-15 14:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-01-08 14:15:03'),
(261, 46, 910, 7, 'Citologia de pele', '2026-01-15 17:30:00', 'Proliferação bacteriana; tratamento tópico indicado.', NULL, NULL, 'Realizado', '2026-01-13 17:59:03'),
(262, 24, 926, 7, 'Hemograma', '2026-01-23 09:00:00', 'Leve leucocitose; correlacionar com o quadro clínico.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-01-22 14:19:03'),
(263, 45, 913, 7, 'Bioquímico renal e hepático', '2026-02-02 10:30:00', 'ALT discretamente elevada; reavaliar em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-01-31 13:23:03'),
(264, 25, 911, 7, 'Teste rápido FIV/FeLV', '2026-02-05 16:30:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-02-04 18:54:03'),
(265, 36, 917, 8, 'Ultrassonografia abdominal', '2026-02-09 16:30:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-01-26 12:42:03'),
(266, 43, 899, 8, 'Urinálise', '2026-02-13 15:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-02-06 18:47:03'),
(267, 24, 925, 8, 'Urinálise', '2026-02-19 16:30:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-02-15 11:04:03'),
(268, 38, 894, 8, 'Eletrocardiograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-02-24 14:30:00'),
(269, 46, 908, 7, 'Bioquímico renal e hepático', '2026-03-04 17:00:00', 'ALT discretamente elevada; reavaliar em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-02-28 19:18:03'),
(270, 16, 971, 8, 'Raio-X de tórax', '2026-03-05 17:00:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-03-04 17:19:03'),
(271, 24, 987, 8, 'Radiografia de quadril', '2026-03-07 11:30:00', NULL, NULL, NULL, 'Cancelado', '2026-03-06 16:34:03'),
(272, 37, 981, 7, 'Urinálise', '2026-03-12 09:00:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-03-02 13:05:03'),
(273, 50, 964, 8, 'Eletrocardiograma', '2026-03-13 10:30:00', 'Ritmo sinusal, sem arritmias.', NULL, NULL, 'Realizado', '2026-03-11 12:44:03'),
(274, 45, 979, 7, 'Urinálise', '2026-03-14 09:00:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-03-10 15:01:03'),
(275, 43, 962, 7, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-04-01 21:00:00'),
(276, 42, 990, 8, 'Ultrassonografia abdominal', '2026-04-06 13:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-04-02 15:16:03'),
(277, 42, 989, 7, 'Eletrocardiograma', '2026-04-10 10:00:00', 'Arritmia sinusal respiratória fisiológica.', NULL, NULL, 'Realizado', '2026-04-09 05:50:03'),
(278, 16, 966, 7, 'Radiografia de quadril', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-04-15 19:30:00'),
(279, 43, 959, 7, 'Bioquímico renal e hepático', '2026-04-15 17:30:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-04-08 20:37:03'),
(280, 45, 1047, 9, 'Hemograma', '2026-04-18 11:00:00', 'Leve leucocitose; correlacionar com o quadro clínico.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-04-16 17:19:03'),
(281, 28, 965, 7, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-04-18 14:30:00'),
(282, 23, 1019, 8, 'Hemograma', '2026-04-20 13:00:00', NULL, 'Jejum de 8 horas.', NULL, 'Cancelado', '2026-04-18 16:20:03'),
(283, 43, 1027, 9, 'Ultrassonografia abdominal', NULL, NULL, 'Jejum de 8 horas.', NULL, 'Solicitado', '2026-04-13 11:10:03'),
(284, 43, 1026, 9, 'Eletrocardiograma', '2026-05-01 15:00:00', 'Arritmia sinusal respiratória fisiológica.', NULL, NULL, 'Realizado', '2026-04-28 20:30:03'),
(285, 16, 1035, 7, 'Radiografia de quadril', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-04 11:30:00'),
(286, 43, 1025, 9, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-07 17:30:00'),
(287, 15, 1020, 7, 'Hemograma', '2026-05-08 17:30:00', 'Sem alterações significativas.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-05-06 23:12:03'),
(288, 40, 1037, 7, 'Ultrassonografia abdominal', '2026-05-13 17:30:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-05-08 11:23:03'),
(289, 25, 1042, 9, 'Urinálise', '2026-05-16 09:30:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-05-15 18:24:03'),
(290, 50, 1028, 7, 'Raio-X de tórax', '2026-05-19 10:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-05-18 21:56:03'),
(291, 24, 1053, 8, 'Citologia de pele', '2026-05-20 08:30:00', 'Proliferação bacteriana; tratamento tópico indicado.', NULL, NULL, 'Realizado', '2026-05-06 17:45:03'),
(292, 46, 1038, 7, 'Radiografia de quadril', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-05-21 13:00:00'),
(293, 16, 1032, 7, 'Hemograma', '2026-05-25 09:00:00', 'Leve leucocitose; correlacionar com o quadro clínico.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-05-20 22:00:03'),
(294, 48, 1021, 8, 'Citologia de pele', '2026-05-28 16:00:00', 'Discreta inflamação, sem fungos.', NULL, NULL, 'Realizado', '2026-05-23 21:03:03'),
(295, 25, 1041, 7, 'Bioquímico renal e hepático', '2026-06-01 09:00:00', 'ALT discretamente elevada; reavaliar em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-05-25 15:02:03'),
(296, 36, 1106, 8, 'Raio-X de tórax', '2026-06-02 08:30:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-05-30 17:33:03'),
(297, 43, 1088, 8, 'Radiografia de quadril', '2026-06-17 08:00:00', 'Articulações coxofemorais sem sinais de displasia.', NULL, NULL, 'Realizado', '2026-06-15 13:07:03'),
(298, 45, 1103, 8, 'Teste rápido FIV/FeLV', '2026-06-23 10:30:00', NULL, NULL, NULL, 'Cancelado', '2026-06-13 18:32:03'),
(299, 38, 1084, 9, 'Citologia de pele', '2026-06-24 10:00:00', 'Discreta inflamação, sem fungos.', NULL, NULL, 'Realizado', '2026-06-22 21:59:03'),
(300, 51, 1107, 7, 'Urinálise', '2026-06-26 09:30:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-06-20 16:24:03'),
(301, 38, 1149, 7, 'Ultrassonografia abdominal', '2026-07-08 13:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-06-28 21:16:03'),
(302, 36, 1166, 7, 'Citologia de pele', NULL, NULL, NULL, NULL, 'Solicitado', '2026-07-07 00:20:03'),
(303, 24, 1179, 8, 'Radiografia de quadril', '2026-07-11 08:00:00', 'Leve incongruência articular; acompanhar.', NULL, NULL, 'Realizado', '2026-07-09 15:26:03'),
(304, 44, 1169, 7, 'Parasitológico de fezes', '2026-07-22 08:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-07-14 14:28:03'),
(305, 43, 1151, 7, 'Hemograma', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-07-25 13:00:00'),
(306, 49, 1182, 7, 'Parasitológico de fezes', NULL, NULL, 'Trazer amostra de fezes fresca.', NULL, 'Solicitado', '2026-07-15 23:29:03'),
(307, 28, 1154, 8, 'Radiografia de quadril', '2026-08-03 13:30:00', 'Articulações coxofemorais sem sinais de displasia.', NULL, NULL, 'Realizado', '2026-08-01 19:42:03'),
(308, 28, 1153, 9, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-08-04 12:00:00'),
(309, 39, 1160, 9, 'Urinálise', '2026-08-07 09:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-07-24 14:00:03'),
(310, 24, 1241, 8, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-08-12 19:00:00'),
(311, 46, 1224, 8, 'Ultrassonografia abdominal', '2026-08-15 11:30:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-14 16:28:03'),
(312, 42, 1245, 9, 'Urinálise', '2026-08-15 11:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-08-05 17:34:03'),
(313, 51, 1237, 9, 'Parasitológico de fezes', '2026-08-17 13:30:00', 'Ovos de helmintos identificados; vermifugação e repetição em 15 dias.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-08-10 19:29:03'),
(314, 39, 1227, 7, 'Parasitológico de fezes', '2026-08-19 10:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-08-15 18:11:03'),
(315, 51, 1236, 8, 'Bioquímico renal e hepático', '2026-08-20 08:30:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-16 10:23:03'),
(316, 23, 1209, 8, 'Radiografia de quadril', '2026-08-25 14:30:00', 'Articulações coxofemorais sem sinais de displasia.', NULL, NULL, 'Realizado', '2026-08-11 14:08:03'),
(317, 40, 1220, 8, 'Teste rápido FIV/FeLV', '2026-08-25 15:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-08-15 20:54:03'),
(318, 49, 1242, 9, 'Raio-X de tórax', '2026-08-26 08:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-08-22 21:13:03'),
(319, 42, 1244, 9, 'Parasitológico de fezes', NULL, NULL, 'Trazer amostra de fezes fresca.', NULL, 'Solicitado', '2026-08-27 17:29:03'),
(320, 46, 1223, 8, 'Urinálise', '2026-08-29 08:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-08-28 12:28:03'),
(321, 51, 1235, 8, 'Ultrassonografia abdominal', '2026-08-31 13:00:00', 'Leve espessamento da parede da vesícula urinária; acompanhar.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-21 21:45:03'),
(322, 37, 1229, 8, 'Raio-X de tórax', '2026-09-01 15:30:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-08-28 12:19:03'),
(323, 51, 1234, 9, 'Teste rápido FIV/FeLV', '2026-09-04 09:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-08-28 15:58:03'),
(324, 39, 1226, 7, 'Teste rápido FIV/FeLV', '2026-09-07 16:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-09-06 18:48:03'),
(325, 48, 1212, 8, 'Ultrassonografia abdominal', '2026-09-07 16:30:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-08-24 19:18:03'),
(326, 25, 1225, 7, 'Hemograma', '2026-09-10 14:30:00', 'Discreta anemia; novo exame em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-09 15:07:03'),
(327, 46, 1286, 7, 'Eletrocardiograma', '2026-09-12 11:00:00', 'Arritmia sinusal respiratória fisiológica.', NULL, NULL, 'Realizado', '2026-09-11 15:12:03'),
(328, 44, 1301, 8, 'Ultrassonografia abdominal', '2026-09-12 11:00:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-09 15:51:03'),
(329, 45, 1292, 8, 'Teste rápido FIV/FeLV', '2026-09-16 14:00:00', 'Não reagente para FIV e FeLV.', NULL, NULL, 'Realizado', '2026-09-15 16:08:03'),
(330, 16, 1282, 8, 'Eletrocardiograma', '2026-09-16 17:00:00', 'Ritmo sinusal, sem arritmias.', NULL, NULL, 'Realizado', '2026-09-11 15:53:03'),
(331, 38, 1273, 9, 'Bioquímico renal e hepático', '2026-09-17 17:00:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-15 12:45:03'),
(332, 16, 1281, 7, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-17 20:30:00'),
(333, 27, 1304, 7, 'Hemograma', '2026-09-21 15:30:00', 'Sem alterações significativas.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-18 21:15:03'),
(334, 24, 1307, 8, 'Raio-X de tórax', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-09-22 11:30:00'),
(335, 28, 1280, 8, 'Eletrocardiograma', '2026-09-25 08:00:00', 'Arritmia sinusal respiratória fisiológica.', NULL, NULL, 'Realizado', '2026-09-21 18:16:03'),
(336, 39, 1290, 7, 'Ultrassonografia abdominal', NULL, NULL, 'Jejum de 8 horas.', NULL, 'Solicitado', '2026-09-23 17:25:03'),
(384, 39, 1289, 8, 'Bioquímico renal e hepático', '2026-09-28 08:30:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-23 16:35:03'),
(385, 37, 1293, 8, 'Bioquímico renal e hepático', '2026-10-01 08:00:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-09-29 20:51:03'),
(386, 44, 1298, 9, 'Urinálise', NULL, NULL, 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Solicitado', '2026-10-01 10:15:03'),
(387, 48, 1271, 9, 'Urinálise', '2026-10-06 13:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-10-02 14:04:03'),
(388, 27, 1302, 7, 'Raio-X de tórax', '2026-10-09 10:00:00', NULL, NULL, NULL, 'Cancelado', '2026-10-02 14:12:03'),
(389, 28, 1278, 8, 'Urinálise', '2026-10-15 10:30:00', 'Sem alterações significativas.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-10-15 11:43:03'),
(390, 23, 1269, 8, 'Raio-X de tórax', '2026-10-17 09:30:00', NULL, NULL, NULL, 'Cancelado', '2026-10-15 23:01:03'),
(391, 28, 1346, 8, 'Bioquímico renal e hepático', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-10-19 11:30:00'),
(392, 27, 1366, 7, 'Radiografia de quadril', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-10-19 12:30:00'),
(393, 46, 1354, 8, 'Raio-X de tórax', '2026-10-23 15:30:00', NULL, NULL, NULL, 'Cancelado', '2026-10-23 13:31:03'),
(394, 48, 1337, 7, 'Eletrocardiograma', '2026-10-24 09:30:00', 'Arritmia sinusal respiratória fisiológica.', NULL, NULL, 'Realizado', '2026-10-22 00:08:03'),
(395, 38, 1341, 8, 'Hemograma', '2026-10-24 09:30:00', 'Discreta anemia; novo exame em 30 dias.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-10-23 21:52:03'),
(396, 46, 1353, 7, 'Raio-X de tórax', '2026-10-24 10:00:00', 'Discreto padrão bronquial; correlacionar com tosse.', NULL, NULL, 'Realizado', '2026-10-23 20:02:03'),
(397, 23, 1333, 9, 'Bioquímico renal e hepático', '2026-10-29 17:00:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-10-24 11:19:03'),
(398, 23, 1332, 9, 'Eletrocardiograma', NULL, NULL, NULL, NULL, 'Solicitado', '2026-10-31 20:22:03'),
(399, 43, 1342, 7, 'Citologia de pele', '2026-11-05 17:00:00', 'Discreta inflamação, sem fungos.', NULL, NULL, 'Realizado', '2026-11-05 16:23:03'),
(400, 38, 1339, 7, 'Radiografia de quadril', '2026-11-09 10:30:00', 'Leve incongruência articular; acompanhar.', NULL, NULL, 'Realizado', '2026-11-02 21:37:03'),
(401, 39, 1359, 7, 'Ultrassonografia abdominal', '2026-11-09 15:30:00', 'Órgãos abdominais sem alterações ecográficas relevantes.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-11-09 16:08:03'),
(402, 40, 1350, 7, 'Parasitológico de fezes', '2026-11-10 09:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-11-09 14:02:03'),
(403, 51, 1361, 7, 'Urinálise', '2026-11-12 13:30:00', 'Presença de cristais em pequena quantidade; ajustar dieta e hidratação.', 'Trazer amostra de urina em frasco fornecido pela clínica.', NULL, 'Realizado', '2026-11-08 06:29:03'),
(404, 44, 1421, 9, 'Bioquímico renal e hepático', '2026-11-13 14:30:00', 'Ureia, creatinina e ALT dentro da referência.', 'Jejum de 8 horas.', NULL, 'Realizado', '2026-11-11 15:41:03'),
(405, 27, 1423, 9, 'Parasitológico de fezes', '2026-11-23 14:00:00', 'Negativo para parasitas.', 'Trazer amostra de fezes fresca.', NULL, 'Realizado', '2026-11-09 12:57:03'),
(406, 23, 1398, 7, 'Raio-X de tórax', '2026-11-24 13:30:00', 'Campos pulmonares sem alterações; silhueta cardíaca normal.', NULL, NULL, 'Realizado', '2026-11-23 16:10:03'),
(407, 16, 1410, 7, 'Citologia de pele', NULL, NULL, 'Solicitado durante a consulta.', NULL, 'Solicitado', '2026-11-27 14:30:00'),
(408, 42, 1431, 9, 'Radiografia de quadril', '2026-12-01 15:00:00', NULL, NULL, NULL, 'Agendado', '2026-11-28 21:49:03'),
(409, 24, 1424, 8, 'Bioquímico renal e hepático', '2026-12-04 10:30:00', NULL, 'Jejum de 8 horas.', NULL, 'Agendado', '2026-11-28 18:11:03'),
(410, 16, 1409, 9, 'Raio-X de tórax', '2026-12-07 17:00:00', NULL, NULL, NULL, 'Agendado', '2026-11-19 05:33:03'),
(411, 44, 1419, 9, 'Parasitológico de fezes', '2026-12-09 08:30:00', NULL, 'Trazer amostra de fezes fresca.', NULL, 'Agendado', '2026-11-18 12:44:03');

-- --------------------------------------------------------

--
-- Estrutura para tabela `funcionarios`
--

CREATE TABLE `funcionarios` (
  `id_funcionario` int(11) NOT NULL,
  `id_cargo` int(11) NOT NULL,
  `nome` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `cpf` varchar(11) NOT NULL,
  `data_nascimento` date NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `telefone` varchar(20) DEFAULT NULL,
  `foto` varchar(255) DEFAULT NULL,
  `especialidade` varchar(150) DEFAULT NULL,
  `crmv` varchar(50) DEFAULT NULL,
  `unidade` varchar(100) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `funcionarios`
--

INSERT INTO `funcionarios` (`id_funcionario`, `id_cargo`, `nome`, `email`, `cpf`, `data_nascimento`, `senha_hash`, `telefone`, `foto`, `especialidade`, `crmv`, `unidade`, `ativo`, `data_cadastro`) VALUES
(7, 3, 'Dra. Gabriella', 'gabriella.teste@petcare.test', '52998224725', '1990-04-15', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', '(11) 90000-0101', NULL, 'Clínica de pequenos animais', NULL, 'PetCare - Unidade Principal', 1, '2026-10-12 18:59:52'),
(8, 3, 'Dra. Renata', 'renata.teste@petcare.test', '11144477735', '1985-08-22', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', '(11) 90000-0102', NULL, 'Dermatologia veterinária', NULL, 'PetCare - Unidade Principal', 1, '2026-10-12 18:59:52'),
(9, 3, 'Dr. Vinicius', 'vinicius.teste@petcare.test', '12345678909', '1988-11-10', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', '(11) 90000-0103', NULL, 'Cirurgia veterinária', NULL, 'PetCare - Unidade Principal', 1, '2026-10-12 18:59:52'),
(10, 1, 'Ana Júlia', 'anaj@gmail.com', '12385256578', '2005-09-27', '$2y$12$elIloLHW2hLnIU4IkHNx/OO9JRQYa4jILmz.oKfwj3ltisOILepRu', '(12) 9915-8742', NULL, 'Clínico Geral', NULL, NULL, 1, '2026-10-13 00:08:30'),
(11, 2, 'Júlia Montibeller', 'juhmontibeller@gmail.com', '15844848449', '2005-10-28', '$2y$10$bCG3tlK7yjGaoZ3JBdxKrOljng8bjSEPek87WGR.XyeBBv6WwKGHK', NULL, NULL, NULL, NULL, NULL, 1, '2026-10-20 04:34:40'),
(12, 3, 'Daniel', 'daniel@gmail.com', '65595958989', '1998-11-09', '$2y$12$Kj3wNkFhK1nXS/3/QMMWWuKcU4h6hT2S1SNyyJ6Q9FH0X49HRt/cm', '', NULL, NULL, NULL, NULL, 1, '2026-12-09 01:23:33');

-- --------------------------------------------------------

--
-- Estrutura para tabela `horarios_funcionarios`
--

CREATE TABLE `horarios_funcionarios` (
  `id_horario` int(11) NOT NULL,
  `id_funcionario` int(11) NOT NULL,
  `dia_semana` tinyint(4) NOT NULL,
  `hora_inicio` time NOT NULL,
  `hora_fim` time NOT NULL,
  `intervalo_minutos` int(11) NOT NULL DEFAULT 30,
  `ativo` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `horarios_funcionarios`
--

INSERT INTO `horarios_funcionarios` (`id_horario`, `id_funcionario`, `dia_semana`, `hora_inicio`, `hora_fim`, `intervalo_minutos`, `ativo`) VALUES
(1, 7, 1, '08:00:00', '12:00:00', 30, 1),
(2, 8, 1, '08:00:00', '12:00:00', 30, 1),
(3, 9, 1, '08:00:00', '12:00:00', 30, 1),
(4, 7, 1, '13:00:00', '18:00:00', 30, 1),
(5, 8, 1, '13:00:00', '18:00:00', 30, 1),
(6, 9, 1, '13:00:00', '18:00:00', 30, 1),
(7, 7, 2, '08:00:00', '12:00:00', 30, 1),
(8, 8, 2, '08:00:00', '12:00:00', 30, 1),
(9, 9, 2, '08:00:00', '12:00:00', 30, 1),
(10, 7, 2, '13:00:00', '18:00:00', 30, 1),
(11, 8, 2, '13:00:00', '18:00:00', 30, 1),
(12, 9, 2, '13:00:00', '18:00:00', 30, 1),
(13, 7, 3, '08:00:00', '12:00:00', 30, 1),
(14, 8, 3, '08:00:00', '12:00:00', 30, 1),
(15, 9, 3, '08:00:00', '12:00:00', 30, 1),
(16, 7, 3, '13:00:00', '18:00:00', 30, 1),
(17, 8, 3, '13:00:00', '18:00:00', 30, 1),
(18, 9, 3, '13:00:00', '18:00:00', 30, 1),
(19, 7, 4, '08:00:00', '12:00:00', 30, 1),
(20, 8, 4, '08:00:00', '12:00:00', 30, 1),
(21, 9, 4, '08:00:00', '12:00:00', 30, 1),
(22, 7, 4, '13:00:00', '18:00:00', 30, 1),
(23, 8, 4, '13:00:00', '18:00:00', 30, 1),
(24, 9, 4, '13:00:00', '18:00:00', 30, 1),
(25, 7, 5, '08:00:00', '12:00:00', 30, 1),
(26, 8, 5, '08:00:00', '12:00:00', 30, 1),
(27, 9, 5, '08:00:00', '12:00:00', 30, 1),
(28, 7, 5, '13:00:00', '18:00:00', 30, 1),
(29, 8, 5, '13:00:00', '18:00:00', 30, 1),
(30, 9, 5, '13:00:00', '18:00:00', 30, 1),
(31, 7, 6, '08:00:00', '12:00:00', 30, 1),
(32, 8, 6, '08:00:00', '12:00:00', 30, 1),
(33, 9, 6, '08:00:00', '12:00:00', 30, 1);

-- --------------------------------------------------------

--
-- Estrutura para tabela `pets`
--

CREATE TABLE `pets` (
  `id_pet` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `id_tutor_secundario` int(11) DEFAULT NULL,
  `nome` varchar(100) NOT NULL,
  `sexo` varchar(20) DEFAULT NULL,
  `peso` decimal(6,2) DEFAULT NULL,
  `especie` varchar(60) NOT NULL,
  `raca` varchar(100) DEFAULT NULL,
  `microchip_rga` varchar(100) DEFAULT NULL,
  `data_nascimento` date DEFAULT NULL,
  `foto` varchar(255) DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp(),
  `cor` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `pets`
--

INSERT INTO `pets` (`id_pet`, `id_cliente`, `id_tutor_secundario`, `nome`, `sexo`, `peso`, `especie`, `raca`, `microchip_rga`, `data_nascimento`, `foto`, `observacoes`, `data_cadastro`, `cor`) VALUES
(15, 15, 34, 'Arizona', 'Fêmea', 0.12, 'Ave', 'Calopsita', NULL, '2020-01-18', '../imagens/foto_arizona.png', NULL, '2026-10-13 00:29:09', 'Cinza'),
(16, 28, NULL, 'Lucy', 'Fêmea', 23.50, 'Cão', 'Dálmata', '900000000000102', '2018-08-07', '../imagens/foto_lucy.png', NULL, '2026-10-14 03:11:18', 'Branco com manchas pretas'),
(23, 16, NULL, 'Amora', 'Fêmea', 28.00, 'Cão', 'Labrador', '900000000000103', '2018-10-14', '../imagens/foto_amora.png', NULL, '2026-10-14 03:13:56', 'Caramelo'),
(24, 20, NULL, 'Thor', 'Macho', 32.50, 'Cão', 'Golden Retriever', '900000000000104', '2021-10-14', '../imagens/foto_thor.png', NULL, '2026-10-14 03:13:56', 'Dourado'),
(25, 29, NULL, 'Mel', 'Fêmea', 4.20, 'Gato', 'British Shorthair', '900000000000105', '2023-10-14', '../imagens/foto_mel.png', NULL, '2026-10-14 03:13:56', 'Cinza azulado'),
(26, 30, NULL, 'Alvin', 'Macho', 0.90, 'Roedor', 'Gerbil', NULL, '2026-04-14', '../imagens/foto_alvin.png', NULL, '2026-10-14 03:13:56', 'Marrom e branco'),
(27, 31, NULL, 'Snow', 'Macho', 3.20, 'Cão', 'Yorkshire Terrier', '900000000000107', '2020-10-14', '../imagens/foto_snow.png', NULL, '2026-10-14 03:13:56', 'Preto e dourado'),
(28, 32, NULL, 'Lobo', 'Macho', 20.00, 'Cão', 'Husky Siberiano', '900000000000108', '2022-10-14', '../imagens/foto_lobo.png', NULL, '2026-10-14 03:13:56', 'Cinza e branco'),
(36, 15, 16, 'Pipoca', 'Fêmea', 6.80, 'Cão', 'Shih Tzu', '900000000000201', '2022-03-12', '../imagens/foto_pipoca.png', 'Pelagem longa; faz tosa higiênica a cada 2 meses.', '2026-10-16 13:12:00', 'Branco e caramelo'),
(37, 15, NULL, 'Nino', 'Macho', 4.30, 'Gato', 'SRD (Vira-lata)', '900000000000202', '2021-07-20', '../imagens/foto_nino.jpg', 'Castrado.', '2026-11-03 18:40:00', 'Preto'),
(38, 16, NULL, 'Bob', 'Macho', 12.40, 'Cão', 'Bulldog Francês', '900000000000203', '2020-05-09', '../imagens/foto_bob.jpg', 'Sensível ao calor; evitar passeios em horários quentes.', '2026-10-19 12:05:00', 'Tigrado'),
(39, 16, NULL, 'Mimi', 'Fêmea', 3.90, 'Gato', 'Persa', '900000000000204', '2019-11-02', '../imagens/foto_mimi.jpg', 'Necessita escovação diária.', '2026-11-09 14:20:00', 'Branco'),
(40, 20, NULL, 'Luna', 'Fêmea', 3.60, 'Gato', 'Siamês', '900000000000205', '2022-08-15', '../imagens/foto_luna.png', 'Castrada.', '2026-10-22 17:30:00', 'Creme com pontas escuras'),
(41, 20, NULL, 'Fofinho', 'Macho', 0.14, 'Roedor', 'Hamster Sírio', NULL, '2026-05-10', '../imagens/foto_fofinho.jpg', NULL, '2026-11-12 19:10:00', 'Dourado'),
(42, 28, NULL, 'Zeca', 'Macho', 7.20, 'Cão', 'Poodle', '900000000000207', '2019-02-14', '../imagens/foto_zeca.jpg', 'Castrado.', '2026-10-17 12:45:00', 'Branco'),
(43, 28, NULL, 'Cacau', 'Fêmea', 7.90, 'Cão', 'Dachshund', '900000000000208', '2023-01-05', '../imagens/foto_cacau.jpg', 'Evitar pular de sofás e escadas.', '2026-11-05 13:30:00', 'Chocolate'),
(44, 29, NULL, 'Simba', 'Macho', 6.80, 'Gato', 'Maine Coon', '900000000000209', '2021-04-11', '../imagens/foto_simba.jpg', 'Castrado.', '2026-10-20 16:15:00', 'Laranja'),
(45, 29, NULL, 'Nina', 'Fêmea', 3.10, 'Gato', 'SRD (Vira-lata)', '900000000000210', '2025-12-02', '../imagens/foto_nina.jpg', 'Adotada recentemente.', '2026-11-16 20:00:00', 'Branca e preta'),
(46, 30, NULL, 'Max', 'Macho', 14.20, 'Cão', 'Beagle', '900000000000211', '2020-09-18', '../imagens/foto_max.jpg', 'Muito ativo; tendência a ganho de peso.', '2026-10-23 11:50:00', 'Tricolor'),
(47, 30, NULL, 'Pingo', 'Macho', 0.03, 'Ave', 'Periquito Australiano', NULL, '2025-06-20', '../imagens/foto_pingo.jpg', NULL, '2026-11-10 17:05:00', 'Verde e amarelo'),
(48, 31, NULL, 'Belinha', 'Fêmea', 3.50, 'Cão', 'Spitz Alemão', '900000000000213', '2021-12-25', '../imagens/foto_belinha.png', NULL, '2026-10-21 19:25:00', 'Laranja'),
(49, 31, NULL, 'Tobias', 'Macho', 0.95, 'Roedor', 'Porquinho-da-índia', NULL, '2025-02-08', '../imagens/foto_tobias.jpg', NULL, '2026-11-18 14:40:00', 'Marrom e branco'),
(50, 32, NULL, 'Duque', 'Macho', 38.50, 'Cão', 'Rottweiler', '900000000000215', '2019-06-30', '../imagens/foto_duque.png', 'Porte grande; contenção reforçada em exames.', '2026-10-18 13:20:00', 'Preto e marrom'),
(51, 32, NULL, 'Safira', 'Fêmea', 4.80, 'Gato', 'Ragdoll', '900000000000216', '2023-05-17', '../imagens/foto_safira.jpg', 'Castrada.', '2026-11-07 12:35:00', 'Branco e cinza'),
(60, 32, NULL, 'Nilo', 'Macho', 5.00, 'Coelho', 'Alabai', NULL, '2024-01-18', 'pet_60_0860ec16b08fe05b8764cc8b.png', NULL, '2026-12-01 13:06:27', 'Branco e marrom');

-- --------------------------------------------------------

--
-- Estrutura para tabela `prontuarios`
--

CREATE TABLE `prontuarios` (
  `id_prontuario` int(11) NOT NULL,
  `id_pet` int(11) NOT NULL,
  `id_consulta` int(11) DEFAULT NULL,
  `id_funcionario` int(11) DEFAULT NULL,
  `data_atendimento` datetime NOT NULL DEFAULT current_timestamp(),
  `queixa` text DEFAULT NULL,
  `diagnostico` text DEFAULT NULL,
  `tratamento` text DEFAULT NULL,
  `peso` decimal(6,2) DEFAULT NULL,
  `temperatura` decimal(4,1) DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `data_criacao` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `prontuarios`
--

INSERT INTO `prontuarios` (`id_prontuario`, `id_pet`, `id_consulta`, `id_funcionario`, `data_atendimento`, `queixa`, `diagnostico`, `tratamento`, `peso`, `temperatura`, `observacoes`, `data_criacao`) VALUES
(1, 15, 41, 9, '2026-02-03 11:35:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 40.2, NULL, '2026-02-03 15:01:00'),
(2, 15, 42, 7, '2026-01-20 16:37:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 40.9, NULL, '2026-01-20 20:11:00'),
(3, 15, 104, 9, '2026-02-10 14:04:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 40.2, NULL, '2026-02-10 17:50:00'),
(4, 16, 43, 7, '2026-01-26 17:10:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 23.17, 39.1, NULL, '2026-01-26 20:30:00'),
(5, 16, 44, 8, '2026-01-20 10:06:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.71, 38.1, NULL, '2026-01-20 13:48:00'),
(6, 16, 106, 7, '2026-02-09 11:08:00', 'Reavaliação: Tosse persistente', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 23.89, 38.5, NULL, '2026-02-09 14:55:00'),
(7, 23, 45, 7, '2026-01-26 15:42:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.84, 39.0, NULL, '2026-01-26 19:19:00'),
(8, 24, 46, 8, '2026-01-10 10:33:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 32.65, 38.4, NULL, '2026-01-10 14:16:00'),
(9, 24, 107, 8, '2026-02-27 08:10:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 33.21, 38.0, NULL, '2026-02-27 11:39:00'),
(10, 25, 48, 8, '2026-01-17 08:03:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.09, 39.1, NULL, '2026-01-17 11:54:00'),
(11, 25, 49, 7, '2026-01-16 14:07:00', 'Bolas de pelo e constipação', 'Tricobezoar leve', 'Laxante, malte e escovação frequente.', 4.26, 38.6, NULL, '2026-01-16 17:53:00'),
(12, 27, 110, 8, '2026-02-24 15:39:00', 'Reavaliação: Dor no ouvido', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.28, 38.4, NULL, '2026-02-24 19:07:00'),
(13, 27, 111, 8, '2026-02-10 11:36:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 3.18, 38.2, NULL, '2026-02-10 15:09:00'),
(14, 36, 115, 8, '2026-02-23 14:05:00', 'Reavaliação: Queda de pelo', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 6.76, 38.5, NULL, '2026-02-23 17:39:00'),
(15, 36, 116, 8, '2026-02-13 13:38:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 6.87, 38.5, NULL, '2026-02-13 17:04:00'),
(16, 36, 117, 8, '2026-02-12 10:35:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 7.00, 38.6, NULL, '2026-02-12 14:09:00'),
(17, 37, 53, 7, '2026-01-14 13:36:00', 'Reavaliação: Alergia nos olhos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 4.24, 38.9, NULL, '2026-01-14 17:24:00'),
(18, 37, 54, 7, '2026-01-05 13:04:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 4.30, 38.7, NULL, '2026-01-05 16:43:00'),
(19, 38, 119, 7, '2026-02-23 10:38:00', 'Reavaliação: Queda de pelo', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 12.08, 38.5, NULL, '2026-02-23 14:24:00'),
(20, 38, 120, 9, '2026-02-20 08:40:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 12.34, 38.4, NULL, '2026-02-20 12:07:00'),
(21, 38, 121, 7, '2026-02-12 11:37:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 12.32, 38.9, NULL, '2026-02-12 15:12:00'),
(22, 39, 55, 8, '2026-02-02 14:12:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.85, 38.2, NULL, '2026-02-02 17:53:00'),
(23, 39, 56, 7, '2026-01-27 11:39:00', 'Dificuldade para urinar', 'Suspeita de cistite idiopática felina', 'Aumento da ingestão de água, analgesia e exames.', 4.00, 38.5, NULL, '2026-01-27 15:01:00'),
(24, 39, 57, 7, '2026-01-23 08:04:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.96, 38.7, NULL, '2026-01-23 11:41:00'),
(25, 39, 123, 7, '2026-02-11 08:05:00', 'Reavaliação: Dificuldade para urinar', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.89, 38.2, NULL, '2026-02-11 11:51:00'),
(26, 40, 124, 7, '2026-02-21 08:03:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 3.67, 38.5, NULL, '2026-02-21 11:36:00'),
(27, 42, 59, 9, '2026-01-01 15:09:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.40, 38.9, NULL, '2026-01-01 18:33:00'),
(28, 43, 125, 8, '2026-02-25 15:05:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 8.04, 38.4, NULL, '2026-02-25 18:54:00'),
(29, 44, 61, 7, '2026-01-12 10:12:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.98, 38.4, NULL, '2026-01-12 13:50:00'),
(30, 47, 67, 8, '2026-02-04 08:10:00', 'Queda de penas', 'Muda fisiológica ou dermatopatia', 'Suplementação e ajuste de manejo.', 0.03, 40.1, NULL, '2026-02-04 11:54:00'),
(31, 47, 68, 7, '2026-01-24 08:09:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.03, 40.1, NULL, '2026-01-24 11:39:00'),
(32, 47, 129, 7, '2026-02-27 15:07:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.03, 41.0, NULL, '2026-02-27 18:41:00'),
(33, 47, 130, 8, '2026-02-17 15:03:00', 'Reavaliação: Queda de penas', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.03, 40.2, NULL, '2026-02-17 18:33:00'),
(34, 48, 70, 7, '2026-02-05 11:08:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 3.50, 38.2, NULL, '2026-02-05 14:53:00'),
(35, 48, 132, 8, '2026-02-28 10:42:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 3.42, 38.1, NULL, '2026-02-28 14:20:00'),
(36, 48, 133, 7, '2026-02-20 11:03:00', 'Reavaliação: Vômito e diarreia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.50, 38.3, NULL, '2026-02-20 14:49:00'),
(37, 48, 135, 8, '2026-02-16 11:37:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 3.44, 39.1, NULL, '2026-02-16 15:03:00'),
(38, 49, 72, 9, '2026-02-07 09:35:00', 'Dentes crescidos', 'Má oclusão dentária', 'Desgaste dentário e dieta rica em fibras.', 0.93, 37.0, NULL, '2026-02-07 13:22:00'),
(39, 49, 73, 8, '2026-01-19 17:34:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.95, 37.1, NULL, '2026-01-19 21:03:00'),
(40, 49, 136, 9, '2026-02-25 14:34:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.98, 37.6, NULL, '2026-02-25 18:19:00'),
(41, 49, 137, 9, '2026-02-18 08:34:00', 'Reavaliação: Dentes crescidos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.94, 37.4, NULL, '2026-02-18 12:09:00'),
(42, 50, 75, 8, '2026-02-05 16:09:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.75, 38.5, NULL, '2026-02-05 19:44:00'),
(43, 50, 77, 7, '2026-01-22 13:04:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 38.33, 39.6, NULL, '2026-01-22 16:40:00'),
(44, 50, 78, 7, '2026-01-09 14:03:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 39.36, 38.5, NULL, '2026-01-09 17:40:00'),
(45, 50, 138, 7, '2026-02-20 08:41:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.28, 38.9, NULL, '2026-02-20 12:16:00'),
(46, 50, 139, 8, '2026-02-19 13:38:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.04, 38.1, NULL, '2026-02-19 17:23:00'),
(47, 51, 79, 9, '2026-02-02 08:03:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 4.81, 38.6, NULL, '2026-02-02 11:46:00'),
(48, 51, 141, 7, '2026-02-17 09:36:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.94, 38.5, NULL, '2026-02-17 13:17:00'),
(49, 51, 142, 9, '2026-02-16 17:35:00', 'Reavaliação: Claudicação (manca de uma pata)', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 4.91, 38.7, NULL, '2026-02-16 21:16:00'),
(50, 51, 143, 8, '2026-02-12 09:39:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 4.81, 39.0, NULL, '2026-02-12 13:07:00'),
(64, 15, 167, 7, '2026-03-24 17:10:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.12, 41.6, NULL, '2026-03-24 20:30:00'),
(65, 15, 168, 8, '2026-03-11 10:42:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 40.2, NULL, '2026-03-11 14:23:00'),
(66, 15, 230, 7, '2026-04-07 09:06:00', 'Reavaliação: Espirros e secreção nasal', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.12, 41.6, NULL, '2026-04-07 12:54:00'),
(67, 16, 231, 8, '2026-04-13 11:37:00', 'Reavaliação: Dor no ouvido', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 22.98, 38.8, NULL, '2026-04-13 15:24:00'),
(68, 16, 232, 8, '2026-04-02 13:40:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 23.83, 38.5, NULL, '2026-04-02 17:04:00'),
(69, 24, 234, 9, '2026-04-13 08:40:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 32.20, 38.2, NULL, '2026-04-13 12:07:00'),
(70, 24, 235, 7, '2026-04-07 17:36:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 32.34, 39.1, NULL, '2026-04-07 21:04:00'),
(71, 24, 236, 9, '2026-03-28 11:07:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 33.33, 38.4, NULL, '2026-03-28 14:30:00'),
(72, 27, 108, 8, '2026-03-06 08:06:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 3.21, 38.2, NULL, '2026-03-06 11:54:00'),
(73, 27, 109, 9, '2026-03-03 13:38:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 3.27, 38.7, NULL, '2026-03-03 17:14:00'),
(74, 27, 170, 8, '2026-03-17 09:06:00', 'Reavaliação: Alergia nos olhos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.22, 38.3, NULL, '2026-03-17 12:32:00'),
(75, 27, 173, 9, '2026-03-11 17:07:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.18, 39.0, NULL, '2026-03-11 20:34:00'),
(76, 27, 175, 8, '2026-03-09 09:09:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.28, 38.3, NULL, '2026-03-09 12:31:00'),
(77, 27, 239, 9, '2026-04-11 08:42:00', 'Reavaliação: Ferida na pata', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.21, 38.5, NULL, '2026-04-11 12:16:00'),
(78, 27, 241, 9, '2026-04-03 15:10:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 3.21, 39.1, NULL, '2026-04-03 18:45:00'),
(79, 28, 176, 7, '2026-03-26 11:39:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.39, 39.0, NULL, '2026-03-26 15:01:00'),
(80, 28, 177, 8, '2026-03-25 08:03:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 20.10, 38.3, NULL, '2026-03-25 11:32:00'),
(81, 28, 178, 7, '2026-03-24 16:40:00', 'Reavaliação: Alergia nos olhos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 19.49, 38.1, NULL, '2026-03-24 20:04:00'),
(82, 28, 180, 7, '2026-03-14 08:04:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 20.35, 38.7, NULL, '2026-03-14 11:46:00'),
(83, 28, 246, 9, '2026-04-06 16:40:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 20.29, 38.7, NULL, '2026-04-06 20:09:00'),
(84, 36, 182, 7, '2026-03-10 10:37:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 6.95, 39.7, NULL, '2026-03-10 14:05:00'),
(85, 36, 248, 9, '2026-04-01 13:36:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.92, 38.2, NULL, '2026-04-01 17:13:00'),
(86, 37, 251, 7, '2026-03-28 10:38:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 4.35, 38.8, NULL, '2026-03-28 14:16:00'),
(87, 39, 122, 7, '2026-03-04 13:33:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 3.84, 38.0, NULL, '2026-03-04 17:14:00'),
(88, 39, 183, 8, '2026-03-24 08:05:00', 'Reavaliação: Queda de pelo', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.80, 38.5, NULL, '2026-03-24 11:41:00'),
(89, 39, 184, 7, '2026-03-23 17:09:00', 'Reavaliação: Bolas de pelo e constipação', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.88, 38.0, NULL, '2026-03-23 20:41:00'),
(90, 39, 185, 7, '2026-03-17 15:42:00', 'Reavaliação: Claudicação (manca de uma pata)', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.97, 38.9, NULL, '2026-03-17 19:12:00'),
(91, 39, 186, 7, '2026-03-16 10:34:00', 'Bolas de pelo e constipação', 'Tricobezoar leve', 'Laxante, malte e escovação frequente.', 3.93, 38.0, NULL, '2026-03-16 14:11:00'),
(92, 39, 187, 8, '2026-03-10 17:34:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 3.87, 39.0, NULL, '2026-03-10 21:24:00'),
(93, 39, 254, 7, '2026-04-07 14:07:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.91, 39.1, NULL, '2026-04-07 17:40:00'),
(94, 39, 255, 8, '2026-04-02 16:40:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 3.95, 38.5, NULL, '2026-04-02 20:16:00'),
(95, 40, 188, 8, '2026-03-26 13:10:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.55, 39.1, NULL, '2026-03-26 16:30:00'),
(96, 40, 256, 9, '2026-04-10 10:05:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.64, 39.1, NULL, '2026-04-10 13:30:00'),
(97, 42, 190, 9, '2026-03-09 13:12:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 7.38, 38.6, NULL, '2026-03-09 16:32:00'),
(98, 43, 191, 8, '2026-03-16 15:09:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 8.11, 38.3, NULL, '2026-03-16 18:52:00'),
(99, 45, 259, 7, '2026-04-02 11:04:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 3.19, 38.1, NULL, '2026-04-02 14:49:00'),
(100, 46, 261, 8, '2026-04-04 08:11:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 14.51, 38.6, NULL, '2026-04-04 11:43:00'),
(101, 47, 194, 7, '2026-03-28 10:08:00', 'Penas arrepiadas e apatia', 'Quadro inespecífico, suspeita infecciosa', 'Aquecimento, suporte e exames.', 0.03, 40.9, NULL, '2026-03-28 13:38:00'),
(102, 47, 195, 7, '2026-03-27 17:39:00', 'Bico crescido demais', 'Crescimento excessivo do bico', 'Desgaste do bico e orientações de manejo.', 0.03, 40.5, NULL, '2026-03-27 21:18:00'),
(103, 47, 196, 7, '2026-03-07 10:08:00', 'Reavaliação: Espirros e secreção nasal', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.03, 41.0, NULL, '2026-03-07 13:47:00'),
(104, 47, 262, 7, '2026-04-13 09:09:00', 'Reavaliação: Penas arrepiadas e apatia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.03, 40.5, NULL, '2026-04-13 12:48:00'),
(105, 47, 263, 7, '2026-04-08 14:36:00', 'Reavaliação: Bico crescido demais', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.03, 41.3, NULL, '2026-04-08 18:12:00'),
(106, 48, 199, 8, '2026-03-09 08:34:00', 'Reavaliação: Dor no ouvido', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.50, 38.3, NULL, '2026-03-09 12:10:00'),
(107, 49, 200, 7, '2026-03-26 10:36:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.95, 38.0, NULL, '2026-03-26 14:22:00'),
(108, 49, 203, 8, '2026-03-11 09:38:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 0.92, 36.9, NULL, '2026-03-11 13:18:00'),
(109, 50, 205, 7, '2026-03-09 17:40:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 39.35, 39.1, NULL, '2026-03-09 21:20:00'),
(110, 50, 265, 7, '2026-04-09 17:33:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 39.63, 38.3, NULL, '2026-04-09 21:18:00'),
(111, 51, 140, 7, '2026-03-07 08:36:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 4.70, 38.3, NULL, '2026-03-07 12:14:00'),
(112, 51, 206, 7, '2026-03-28 09:40:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 4.77, 39.0, NULL, '2026-03-28 13:22:00'),
(113, 51, 269, 7, '2026-04-08 17:37:00', 'Reavaliação: Mau hálito e tártaro', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 4.82, 39.0, NULL, '2026-04-08 21:09:00'),
(127, 15, 356, 8, '2026-05-25 08:37:00', 'Reavaliação: Perda de peso', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.12, 40.0, NULL, '2026-05-25 12:20:00'),
(128, 15, 358, 8, '2026-05-13 11:09:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.12, 40.6, NULL, '2026-05-13 14:51:00'),
(129, 16, 293, 9, '2026-05-09 11:10:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 23.79, 38.2, NULL, '2026-05-09 14:32:00'),
(130, 24, 233, 8, '2026-04-16 10:42:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 31.77, 38.3, NULL, '2026-04-16 14:10:00'),
(131, 24, 295, 7, '2026-05-04 09:33:00', 'Reavaliação: Febre', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 31.63, 38.3, NULL, '2026-05-04 13:04:00'),
(132, 24, 296, 7, '2026-04-21 13:37:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 33.31, 39.6, NULL, '2026-04-21 17:04:00'),
(133, 24, 297, 7, '2026-04-17 10:34:00', 'Reavaliação: Pulgas e carrapatos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 31.78, 38.9, NULL, '2026-04-17 14:24:00'),
(134, 25, 237, 8, '2026-04-15 17:04:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.19, 39.1, NULL, '2026-04-15 20:49:00'),
(135, 27, 299, 7, '2026-04-25 08:33:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.16, 38.2, NULL, '2026-04-25 12:03:00'),
(136, 27, 300, 7, '2026-04-20 16:37:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 3.20, 40.2, NULL, '2026-04-20 20:16:00'),
(137, 27, 365, 8, '2026-05-14 09:06:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 3.26, 38.3, NULL, '2026-05-14 12:38:00'),
(138, 28, 245, 9, '2026-04-15 11:03:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.50, 39.1, NULL, '2026-04-15 14:39:00'),
(139, 28, 301, 7, '2026-05-08 11:09:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.34, 38.9, NULL, '2026-05-08 14:47:00'),
(140, 36, 303, 7, '2026-05-02 09:06:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 6.78, 38.2, NULL, '2026-05-02 12:35:00'),
(141, 36, 367, 7, '2026-05-14 11:05:00', 'Reavaliação: Vômito e diarreia', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 6.70, 39.1, NULL, '2026-05-14 14:41:00'),
(142, 37, 305, 7, '2026-05-07 13:12:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.21, 38.5, NULL, '2026-05-07 16:32:00'),
(143, 37, 306, 8, '2026-04-20 10:37:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 4.31, 38.8, NULL, '2026-04-20 14:08:00'),
(144, 37, 369, 9, '2026-05-21 13:04:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 4.35, 39.1, NULL, '2026-05-21 16:34:00'),
(145, 38, 307, 7, '2026-04-28 14:37:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.64, 38.3, NULL, '2026-04-28 18:22:00'),
(146, 39, 308, 8, '2026-04-21 10:09:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 3.89, 38.5, NULL, '2026-04-21 13:53:00'),
(147, 39, 372, 7, '2026-05-13 11:34:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.87, 38.6, NULL, '2026-05-13 15:19:00'),
(148, 42, 312, 9, '2026-05-06 13:40:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 7.40, 40.4, NULL, '2026-05-06 17:02:00'),
(149, 42, 313, 9, '2026-04-28 10:09:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.28, 38.4, NULL, '2026-04-28 13:51:00'),
(150, 42, 377, 7, '2026-05-25 11:33:00', 'Reavaliação: Tosse persistente', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 7.38, 38.3, NULL, '2026-05-25 15:10:00'),
(151, 42, 378, 8, '2026-05-18 08:04:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 7.21, 39.1, NULL, '2026-05-18 11:55:00'),
(152, 42, 379, 7, '2026-05-15 10:12:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 7.01, 39.1, NULL, '2026-05-15 13:49:00'),
(153, 43, 314, 7, '2026-04-20 10:03:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.72, 38.2, NULL, '2026-04-20 13:31:00'),
(154, 44, 315, 7, '2026-05-08 13:11:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.99, 38.5, NULL, '2026-05-08 16:44:00'),
(155, 45, 381, 8, '2026-05-15 08:38:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 3.18, 38.9, NULL, '2026-05-15 12:20:00'),
(156, 46, 318, 8, '2026-05-12 10:11:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.29, 38.2, NULL, '2026-05-12 13:35:00'),
(157, 46, 319, 7, '2026-04-21 09:03:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 13.79, 38.8, NULL, '2026-04-21 12:53:00'),
(158, 46, 387, 7, '2026-05-18 08:05:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 14.20, 38.3, NULL, '2026-05-18 11:39:00'),
(159, 47, 320, 9, '2026-05-08 16:11:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.03, 40.7, NULL, '2026-05-08 19:41:00'),
(160, 47, 321, 7, '2026-05-06 15:10:00', 'Reavaliação: Falta de apetite', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.03, 41.1, NULL, '2026-05-06 18:48:00'),
(161, 47, 322, 8, '2026-05-05 10:04:00', 'Queda de penas', 'Muda fisiológica ou dermatopatia', 'Suplementação e ajuste de manejo.', 0.03, 41.4, NULL, '2026-05-05 13:53:00'),
(162, 47, 323, 7, '2026-04-21 10:40:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 0.03, 40.5, NULL, '2026-04-21 14:18:00'),
(163, 47, 388, 9, '2026-05-21 16:34:00', 'Reavaliação: Perda de peso', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.03, 40.3, NULL, '2026-05-21 20:18:00'),
(164, 47, 389, 8, '2026-05-18 11:07:00', 'Reavaliação: Queda de penas', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.03, 41.7, NULL, '2026-05-18 14:37:00'),
(165, 48, 324, 8, '2026-04-30 08:03:00', 'Reavaliação: Febre', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.55, 38.8, NULL, '2026-04-30 11:32:00'),
(166, 48, 325, 8, '2026-04-20 13:37:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 3.58, 40.2, NULL, '2026-04-20 17:14:00'),
(167, 49, 326, 8, '2026-05-09 11:12:00', 'Diarreia', 'Distúrbio digestivo', 'Ajuste de dieta e hidratação.', 0.98, 36.9, NULL, '2026-05-09 14:33:00'),
(168, 49, 327, 8, '2026-05-05 09:39:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.93, 38.3, NULL, '2026-05-05 13:17:00'),
(169, 49, 392, 9, '2026-05-18 08:05:00', 'Dentes crescidos', 'Má oclusão dentária', 'Desgaste dentário e dieta rica em fibras.', 0.96, 37.8, NULL, '2026-05-18 11:55:00'),
(170, 50, 393, 7, '2026-05-23 10:38:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.62, 38.7, NULL, '2026-05-23 14:16:00'),
(171, 50, 394, 7, '2026-05-21 11:04:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 38.53, 39.1, NULL, '2026-05-21 14:40:00'),
(172, 50, 395, 7, '2026-05-12 17:41:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 37.38, 38.5, NULL, '2026-05-12 21:01:00'),
(173, 51, 267, 7, '2026-04-14 13:04:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 4.67, 38.3, NULL, '2026-04-14 16:51:00'),
(174, 51, 268, 7, '2026-04-13 13:05:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.70, 38.2, NULL, '2026-04-13 16:37:00'),
(175, 51, 330, 9, '2026-05-01 14:33:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 4.91, 39.1, NULL, '2026-05-01 18:03:00'),
(176, 51, 331, 7, '2026-04-27 10:42:00', 'Bolas de pelo e constipação', 'Tricobezoar leve', 'Laxante, malte e escovação frequente.', 4.79, 38.6, NULL, '2026-04-27 14:03:00'),
(190, 15, 419, 9, '2026-06-04 10:37:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 40.8, NULL, '2026-06-04 14:23:00'),
(191, 16, 359, 8, '2026-05-26 15:03:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 23.08, 38.1, NULL, '2026-05-26 18:48:00'),
(192, 16, 420, 7, '2026-06-22 11:11:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.82, 38.9, NULL, '2026-06-22 14:51:00'),
(193, 16, 421, 7, '2026-06-19 11:38:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.31, 38.6, NULL, '2026-06-19 15:22:00'),
(194, 23, 423, 7, '2026-06-19 09:39:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.78, 38.5, NULL, '2026-06-19 13:03:00'),
(195, 24, 361, 9, '2026-05-28 11:39:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 32.27, 38.0, NULL, '2026-05-28 15:08:00'),
(196, 24, 486, 9, '2026-06-29 15:39:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 32.77, 38.3, NULL, '2026-06-29 19:20:00'),
(197, 25, 426, 8, '2026-06-15 08:06:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 4.26, 38.1, NULL, '2026-06-15 11:32:00'),
(198, 25, 427, 8, '2026-06-02 13:35:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 4.16, 38.9, NULL, '2026-06-02 17:19:00'),
(199, 25, 487, 7, '2026-06-26 15:40:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.27, 39.1, NULL, '2026-06-26 19:07:00'),
(200, 27, 488, 9, '2026-07-02 10:11:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.28, 38.0, NULL, '2026-07-02 13:48:00'),
(201, 28, 491, 7, '2026-07-02 09:33:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 19.53, 38.7, NULL, '2026-07-02 13:01:00'),
(202, 36, 431, 8, '2026-06-19 11:36:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.69, 38.4, NULL, '2026-06-19 15:07:00'),
(203, 37, 368, 9, '2026-06-01 09:05:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 4.31, 38.2, NULL, '2026-06-01 12:46:00'),
(204, 37, 433, 8, '2026-06-11 11:40:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 4.42, 38.1, NULL, '2026-06-11 15:16:00'),
(205, 38, 434, 8, '2026-06-19 10:07:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 12.59, 38.5, NULL, '2026-06-19 13:33:00'),
(206, 38, 435, 8, '2026-06-11 11:08:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.75, 38.6, NULL, '2026-06-11 14:51:00'),
(207, 38, 437, 7, '2026-06-04 16:41:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.71, 39.0, NULL, '2026-06-04 20:01:00'),
(208, 38, 496, 8, '2026-06-26 08:10:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 12.68, 38.7, NULL, '2026-06-26 11:30:00'),
(209, 39, 438, 8, '2026-06-22 14:09:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 3.81, 39.9, NULL, '2026-06-22 17:33:00'),
(210, 39, 439, 9, '2026-06-08 16:36:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.96, 38.7, NULL, '2026-06-08 20:12:00'),
(211, 39, 497, 8, '2026-06-23 11:38:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.90, 39.0, NULL, '2026-06-23 15:11:00'),
(212, 40, 499, 7, '2026-06-30 17:05:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 3.58, 38.9, NULL, '2026-06-30 20:41:00'),
(213, 42, 374, 7, '2026-05-28 08:42:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 7.09, 38.7, NULL, '2026-05-28 12:16:00'),
(214, 42, 375, 7, '2026-05-27 14:12:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.02, 38.5, NULL, '2026-05-27 17:52:00'),
(215, 42, 441, 8, '2026-06-17 11:11:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 7.08, 38.0, NULL, '2026-06-17 14:54:00'),
(216, 42, 500, 8, '2026-07-01 08:03:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 7.16, 38.5, NULL, '2026-07-01 11:45:00'),
(217, 42, 501, 8, '2026-06-29 16:11:00', 'Reavaliação: Queda de pelo', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 7.37, 38.4, NULL, '2026-06-29 19:38:00'),
(218, 43, 443, 8, '2026-06-05 08:40:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 7.89, 38.6, NULL, '2026-06-05 12:10:00'),
(219, 44, 444, 9, '2026-06-10 09:38:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 6.60, 38.8, NULL, '2026-06-10 13:11:00'),
(220, 44, 505, 8, '2026-06-30 10:36:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.87, 38.5, NULL, '2026-06-30 14:23:00'),
(221, 45, 448, 9, '2026-06-11 11:03:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 3.15, 38.3, NULL, '2026-06-11 14:38:00'),
(222, 46, 382, 7, '2026-05-30 11:41:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 14.10, 38.8, NULL, '2026-05-30 15:01:00'),
(223, 46, 383, 9, '2026-05-29 08:11:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 13.78, 38.1, NULL, '2026-05-29 11:32:00'),
(224, 46, 384, 9, '2026-05-28 09:37:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 13.93, 38.3, NULL, '2026-05-28 13:16:00'),
(225, 46, 385, 7, '2026-05-27 15:33:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 13.93, 38.9, NULL, '2026-05-27 19:19:00'),
(226, 46, 449, 7, '2026-06-13 09:12:00', 'Reavaliação: Falta de apetite', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 14.41, 39.1, NULL, '2026-06-13 12:33:00'),
(227, 46, 450, 9, '2026-06-08 17:12:00', 'Reavaliação: Ferida na pata', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 14.49, 38.1, NULL, '2026-06-08 20:53:00'),
(228, 46, 509, 9, '2026-06-27 08:42:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 13.99, 38.5, NULL, '2026-06-27 12:04:00'),
(229, 47, 451, 7, '2026-06-17 08:33:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.03, 40.4, NULL, '2026-06-17 12:21:00'),
(230, 47, 513, 7, '2026-06-23 13:37:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.03, 41.4, NULL, '2026-06-23 17:12:00'),
(231, 48, 453, 7, '2026-06-15 15:39:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.53, 38.2, NULL, '2026-06-15 19:20:00'),
(232, 48, 515, 9, '2026-06-24 09:03:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 3.60, 38.7, NULL, '2026-06-24 12:36:00'),
(233, 48, 516, 9, '2026-06-23 10:41:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 3.48, 38.2, NULL, '2026-06-23 14:15:00'),
(234, 49, 391, 9, '2026-06-02 10:37:00', 'Reavaliação: Dentes crescidos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.97, 37.0, NULL, '2026-06-02 14:02:00'),
(235, 49, 455, 8, '2026-06-09 15:05:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 0.96, 37.0, NULL, '2026-06-09 18:46:00'),
(236, 50, 456, 9, '2026-06-18 10:41:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 38.85, 39.1, NULL, '2026-06-18 14:14:00'),
(237, 50, 457, 7, '2026-06-05 17:06:00', 'Reavaliação: Perda de peso', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 39.00, 39.2, NULL, '2026-06-05 20:47:00'),
(238, 50, 518, 9, '2026-06-29 10:09:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 38.62, 38.9, NULL, '2026-06-29 13:43:00'),
(239, 50, 519, 7, '2026-06-27 11:36:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 39.51, 38.8, NULL, '2026-06-27 15:20:00'),
(253, 15, 482, 7, '2026-07-04 11:10:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.12, 41.0, NULL, '2026-07-04 14:35:00'),
(254, 16, 545, 9, '2026-07-09 14:03:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 23.70, 38.2, NULL, '2026-07-09 17:48:00'),
(255, 16, 612, 9, '2026-08-03 11:33:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.15, 39.1, NULL, '2026-08-03 15:25:00'),
(256, 16, 613, 8, '2026-07-31 10:11:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.64, 38.4, NULL, '2026-07-31 13:43:00'),
(257, 23, 483, 7, '2026-07-07 13:08:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 27.21, 38.1, NULL, '2026-07-07 16:51:00'),
(258, 23, 546, 7, '2026-07-25 11:06:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.46, 39.1, NULL, '2026-07-25 14:51:00'),
(259, 23, 547, 7, '2026-07-15 13:07:00', 'Reavaliação: Perda de peso', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 27.34, 38.5, NULL, '2026-07-15 16:50:00'),
(260, 23, 548, 8, '2026-07-14 15:03:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 27.20, 39.0, NULL, '2026-07-14 18:31:00'),
(261, 24, 549, 7, '2026-07-21 10:08:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 33.40, 38.9, NULL, '2026-07-21 13:49:00'),
(262, 24, 550, 7, '2026-07-14 11:05:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 32.37, 38.9, NULL, '2026-07-14 14:30:00'),
(263, 24, 617, 7, '2026-07-31 11:10:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 32.41, 38.2, NULL, '2026-07-31 14:43:00'),
(264, 26, 552, 9, '2026-07-27 15:42:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.91, 37.2, NULL, '2026-07-27 19:15:00'),
(265, 27, 553, 8, '2026-07-15 16:08:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.23, 38.2, NULL, '2026-07-15 19:52:00'),
(266, 28, 554, 7, '2026-07-17 10:37:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 20.49, 38.4, NULL, '2026-07-17 14:18:00'),
(267, 36, 556, 7, '2026-07-15 16:05:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 6.93, 38.2, NULL, '2026-07-15 19:31:00'),
(268, 37, 557, 9, '2026-07-11 11:11:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.29, 38.8, NULL, '2026-07-11 14:49:00'),
(269, 37, 624, 7, '2026-08-01 11:34:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.31, 38.4, NULL, '2026-08-01 15:19:00'),
(270, 38, 492, 9, '2026-07-07 10:09:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.39, 38.1, NULL, '2026-07-07 13:34:00'),
(271, 38, 494, 8, '2026-07-03 11:04:00', 'Reavaliação: Queda de pelo', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 12.66, 38.5, NULL, '2026-07-03 14:37:00'),
(272, 38, 495, 9, '2026-07-02 16:10:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.54, 38.4, NULL, '2026-07-02 19:55:00'),
(273, 38, 559, 9, '2026-07-24 14:12:00', 'Reavaliação: Ferida na pata', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 12.70, 38.1, NULL, '2026-07-24 17:51:00'),
(274, 38, 560, 9, '2026-07-17 13:34:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 12.16, 38.9, NULL, '2026-07-17 17:14:00'),
(275, 38, 561, 9, '2026-07-13 15:04:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 12.66, 38.8, NULL, '2026-07-13 18:51:00'),
(276, 39, 562, 9, '2026-07-10 15:09:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 3.96, 38.1, NULL, '2026-07-10 18:44:00'),
(277, 40, 498, 7, '2026-07-06 08:42:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.67, 38.4, NULL, '2026-07-06 12:14:00'),
(278, 40, 564, 9, '2026-07-24 17:04:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 3.51, 38.6, NULL, '2026-07-24 20:37:00'),
(279, 40, 565, 7, '2026-07-21 15:35:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 3.63, 39.2, NULL, '2026-07-21 19:22:00'),
(280, 40, 566, 7, '2026-07-13 14:42:00', 'Bolas de pelo e constipação', 'Tricobezoar leve', 'Laxante, malte e escovação frequente.', 3.54, 39.2, NULL, '2026-07-13 18:18:00'),
(281, 40, 630, 9, '2026-07-31 14:10:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.49, 39.2, NULL, '2026-07-31 17:53:00'),
(282, 42, 568, 7, '2026-07-14 13:09:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.05, 38.4, NULL, '2026-07-14 16:52:00'),
(283, 42, 569, 8, '2026-07-10 10:04:00', 'Reavaliação: Falta de apetite', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 7.15, 39.0, NULL, '2026-07-10 13:48:00'),
(284, 43, 570, 8, '2026-07-28 08:37:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.89, 38.2, NULL, '2026-07-28 12:21:00'),
(285, 43, 634, 7, '2026-07-29 11:40:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 8.07, 38.7, NULL, '2026-07-29 15:06:00'),
(286, 45, 506, 9, '2026-07-06 11:41:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 3.14, 39.1, NULL, '2026-07-06 15:15:00'),
(287, 45, 571, 9, '2026-07-18 09:12:00', 'Reavaliação: Mau hálito e tártaro', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.15, 39.0, NULL, '2026-07-18 12:30:00'),
(288, 45, 572, 8, '2026-07-11 11:34:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.17, 38.3, NULL, '2026-07-11 15:22:00'),
(289, 45, 642, 7, '2026-08-03 16:09:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 3.06, 38.9, NULL, '2026-08-03 19:32:00'),
(290, 46, 574, 8, '2026-07-18 09:35:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.03, 38.1, NULL, '2026-07-18 13:20:00'),
(291, 46, 575, 7, '2026-07-17 11:33:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.42, 38.0, NULL, '2026-07-17 15:14:00'),
(292, 47, 644, 7, '2026-08-01 10:06:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.03, 40.2, NULL, '2026-08-01 13:54:00'),
(293, 48, 514, 9, '2026-07-04 10:10:00', 'Reavaliação: Claudicação (manca de uma pata)', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.44, 39.2, NULL, '2026-07-04 13:54:00'),
(294, 48, 576, 7, '2026-07-22 15:05:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.55, 38.5, NULL, '2026-07-22 18:34:00'),
(295, 48, 578, 7, '2026-07-08 16:03:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 3.54, 38.8, NULL, '2026-07-08 19:53:00'),
(296, 49, 517, 7, '2026-07-03 15:08:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.95, 38.2, NULL, '2026-07-03 18:32:00'),
(297, 49, 579, 7, '2026-07-25 10:06:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.97, 36.8, NULL, '2026-07-25 13:41:00'),
(298, 50, 580, 8, '2026-07-27 08:42:00', 'Reavaliação: Pulgas e carrapatos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 37.79, 38.8, NULL, '2026-07-27 12:05:00'),
(299, 50, 581, 8, '2026-07-18 10:06:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 38.34, 38.1, NULL, '2026-07-18 13:45:00'),
(300, 50, 582, 9, '2026-07-16 08:10:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.73, 39.2, NULL, '2026-07-16 11:34:00'),
(301, 50, 583, 7, '2026-07-13 17:37:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 37.54, 38.6, NULL, '2026-07-13 21:03:00'),
(302, 51, 520, 7, '2026-07-07 16:03:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 4.83, 38.0, NULL, '2026-07-07 19:30:00'),
(316, 15, 608, 7, '2026-08-12 15:38:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.12, 40.7, NULL, '2026-08-12 19:00:00'),
(317, 16, 609, 8, '2026-08-17 08:34:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 23.20, 38.5, NULL, '2026-08-17 12:09:00'),
(318, 16, 610, 7, '2026-08-13 09:35:00', 'Reavaliação: Claudicação (manca de uma pata)', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 23.22, 38.2, NULL, '2026-08-13 13:07:00'),
(319, 16, 611, 7, '2026-08-04 17:41:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 23.71, 38.5, NULL, '2026-08-04 21:13:00'),
(320, 16, 671, 8, '2026-08-29 09:41:00', 'Reavaliação: Dor no ouvido', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 23.60, 38.2, NULL, '2026-08-29 13:03:00'),
(321, 23, 672, 8, '2026-08-31 09:38:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.64, 38.6, NULL, '2026-08-31 13:22:00'),
(322, 24, 614, 7, '2026-08-17 09:36:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 31.94, 38.5, NULL, '2026-08-17 13:25:00');
INSERT INTO `prontuarios` (`id_prontuario`, `id_pet`, `id_consulta`, `id_funcionario`, `data_atendimento`, `queixa`, `diagnostico`, `tratamento`, `peso`, `temperatura`, `observacoes`, `data_criacao`) VALUES
(323, 24, 616, 8, '2026-08-11 13:12:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 33.05, 38.6, NULL, '2026-08-11 16:45:00'),
(324, 25, 674, 9, '2026-08-27 17:05:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.07, 38.8, NULL, '2026-08-27 20:55:00'),
(325, 25, 675, 7, '2026-08-26 09:08:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.13, 38.6, NULL, '2026-08-26 12:44:00'),
(326, 26, 618, 7, '2026-08-11 16:36:00', 'Diarreia', 'Distúrbio digestivo', 'Ajuste de dieta e hidratação.', 0.88, 37.2, NULL, '2026-08-11 20:12:00'),
(327, 26, 676, 7, '2026-08-25 17:04:00', 'Reavaliação: Diarreia', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.88, 38.1, NULL, '2026-08-25 20:36:00'),
(328, 27, 619, 9, '2026-08-12 17:36:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 3.16, 38.8, NULL, '2026-08-12 21:03:00'),
(329, 27, 620, 8, '2026-08-11 10:41:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 3.21, 38.8, NULL, '2026-08-11 14:07:00'),
(330, 27, 677, 7, '2026-09-03 09:33:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 3.23, 38.4, NULL, '2026-09-03 13:12:00'),
(331, 27, 678, 7, '2026-09-01 14:03:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.29, 38.9, NULL, '2026-09-01 17:54:00'),
(332, 28, 679, 9, '2026-09-02 11:41:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.27, 38.6, NULL, '2026-09-02 15:17:00'),
(333, 36, 622, 7, '2026-08-12 13:35:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.89, 38.7, NULL, '2026-08-12 17:14:00'),
(334, 36, 681, 7, '2026-08-29 09:42:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 6.93, 38.3, NULL, '2026-08-29 13:11:00'),
(335, 36, 682, 7, '2026-08-27 16:03:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 6.96, 38.3, NULL, '2026-08-27 19:32:00'),
(336, 37, 623, 8, '2026-08-05 15:37:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.25, 38.7, NULL, '2026-08-05 19:16:00'),
(337, 38, 685, 9, '2026-08-29 11:38:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 12.37, 38.6, NULL, '2026-08-29 15:13:00'),
(338, 39, 626, 7, '2026-08-11 11:12:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.99, 38.4, NULL, '2026-08-11 14:52:00'),
(339, 40, 628, 7, '2026-08-08 08:40:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 3.63, 38.1, NULL, '2026-08-08 12:10:00'),
(340, 40, 629, 9, '2026-08-06 09:06:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 3.57, 39.2, NULL, '2026-08-06 12:47:00'),
(341, 40, 686, 7, '2026-08-24 10:37:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 3.51, 38.9, NULL, '2026-08-24 14:16:00'),
(342, 40, 687, 9, '2026-08-22 08:11:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.66, 38.1, NULL, '2026-08-22 11:49:00'),
(343, 40, 688, 9, '2026-08-21 09:39:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.63, 38.6, NULL, '2026-08-21 13:07:00'),
(344, 40, 760, 8, '2026-09-04 08:34:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.66, 39.1, NULL, '2026-09-04 12:24:00'),
(345, 41, 691, 7, '2026-08-28 15:38:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.14, 38.5, NULL, '2026-08-28 19:17:00'),
(346, 41, 693, 7, '2026-08-25 16:04:00', 'Diarreia', 'Distúrbio digestivo', 'Ajuste de dieta e hidratação.', 0.14, 38.6, NULL, '2026-08-25 19:36:00'),
(347, 41, 694, 8, '2026-08-22 11:36:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 0.14, 38.5, NULL, '2026-08-22 15:20:00'),
(348, 42, 695, 8, '2026-08-28 09:42:00', 'Reavaliação: Pulgas e carrapatos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 7.04, 38.2, NULL, '2026-08-28 13:13:00'),
(349, 42, 696, 8, '2026-08-20 14:33:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 7.21, 38.3, NULL, '2026-08-20 18:05:00'),
(350, 43, 698, 7, '2026-08-26 08:05:00', 'Reavaliação: Alergia nos olhos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 8.04, 39.2, NULL, '2026-08-26 11:55:00'),
(351, 43, 700, 7, '2026-08-19 15:37:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 7.72, 39.0, NULL, '2026-08-19 19:22:00'),
(352, 43, 765, 7, '2026-09-04 08:04:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 8.09, 39.0, NULL, '2026-09-04 11:45:00'),
(353, 44, 701, 7, '2026-09-03 13:12:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.98, 39.2, NULL, '2026-09-03 16:51:00'),
(354, 45, 638, 7, '2026-08-19 13:11:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 3.16, 38.8, NULL, '2026-08-19 16:41:00'),
(355, 45, 639, 9, '2026-08-18 11:07:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.06, 38.8, NULL, '2026-08-18 14:53:00'),
(356, 45, 640, 7, '2026-08-17 17:34:00', 'Reavaliação: Vômito e diarreia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.08, 38.5, NULL, '2026-08-17 21:04:00'),
(357, 45, 641, 7, '2026-08-05 16:10:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 3.13, 39.8, NULL, '2026-08-05 19:43:00'),
(358, 45, 702, 7, '2026-08-22 08:11:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.04, 38.0, NULL, '2026-08-22 11:33:00'),
(359, 46, 703, 8, '2026-09-01 17:39:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 14.08, 39.8, NULL, '2026-09-01 21:24:00'),
(360, 46, 704, 8, '2026-08-27 17:03:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 14.21, 38.1, NULL, '2026-08-27 20:34:00'),
(361, 48, 705, 8, '2026-09-02 10:38:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 3.57, 39.2, NULL, '2026-09-02 14:00:00'),
(362, 50, 646, 7, '2026-08-17 08:42:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 39.38, 39.6, NULL, '2026-08-17 12:19:00'),
(363, 50, 647, 9, '2026-08-13 15:07:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 37.81, 38.6, NULL, '2026-08-13 18:40:00'),
(364, 50, 707, 9, '2026-08-25 09:10:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.58, 38.8, NULL, '2026-08-25 12:52:00'),
(365, 51, 709, 9, '2026-09-03 13:03:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 4.74, 38.8, NULL, '2026-09-03 16:38:00'),
(379, 15, 798, 8, '2026-09-24 17:41:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 41.4, NULL, '2026-09-24 21:23:00'),
(380, 16, 736, 7, '2026-09-14 15:04:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 23.25, 38.1, NULL, '2026-09-14 18:37:00'),
(381, 16, 737, 7, '2026-09-09 14:12:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 23.56, 39.1, NULL, '2026-09-09 17:43:00'),
(382, 16, 738, 8, '2026-09-07 15:12:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 23.48, 38.6, NULL, '2026-09-07 18:45:00'),
(383, 16, 739, 8, '2026-09-05 11:39:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 23.29, 38.4, NULL, '2026-09-05 15:02:00'),
(384, 16, 799, 9, '2026-10-03 08:35:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 23.61, 39.0, NULL, '2026-10-03 12:19:00'),
(385, 16, 800, 7, '2026-09-28 14:03:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 23.35, 38.4, NULL, '2026-09-28 17:36:00'),
(386, 16, 801, 7, '2026-09-21 10:39:00', 'Reavaliação: Queda de pelo', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 24.05, 39.1, NULL, '2026-09-21 14:22:00'),
(387, 16, 802, 8, '2026-09-19 11:41:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 23.19, 38.0, NULL, '2026-09-19 15:09:00'),
(388, 24, 742, 9, '2026-09-16 14:12:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 32.80, 39.2, NULL, '2026-09-16 17:39:00'),
(389, 26, 745, 7, '2026-09-11 08:33:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 0.88, 37.9, NULL, '2026-09-11 12:22:00'),
(390, 26, 807, 7, '2026-09-24 17:06:00', 'Reavaliação: Falta de apetite', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.90, 37.5, NULL, '2026-09-24 20:53:00'),
(391, 28, 748, 7, '2026-09-16 15:41:00', 'Reavaliação: Tosse persistente', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 19.62, 38.1, NULL, '2026-09-16 19:21:00'),
(392, 28, 749, 7, '2026-09-07 11:37:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 19.79, 38.0, NULL, '2026-09-07 15:11:00'),
(393, 28, 809, 8, '2026-10-01 08:35:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 19.91, 38.9, NULL, '2026-10-01 12:01:00'),
(394, 28, 810, 9, '2026-09-24 09:33:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 19.46, 38.7, NULL, '2026-09-24 13:13:00'),
(395, 28, 811, 7, '2026-09-23 14:41:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.59, 39.1, NULL, '2026-09-23 18:20:00'),
(396, 36, 750, 8, '2026-09-17 16:12:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 6.80, 38.3, NULL, '2026-09-17 19:30:00'),
(397, 36, 751, 8, '2026-09-09 13:37:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 6.74, 39.1, NULL, '2026-09-09 17:11:00'),
(398, 36, 752, 7, '2026-09-08 10:05:00', 'Reavaliação: Pulgas e carrapatos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 6.94, 38.9, NULL, '2026-09-08 13:35:00'),
(399, 36, 753, 7, '2026-09-05 11:08:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 6.89, 38.1, NULL, '2026-09-05 14:30:00'),
(400, 36, 814, 8, '2026-09-29 11:41:00', 'Reavaliação: Dor no ouvido', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 6.83, 38.8, NULL, '2026-09-29 15:16:00'),
(401, 36, 815, 7, '2026-09-21 13:09:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 6.76, 38.3, NULL, '2026-09-21 16:49:00'),
(402, 38, 754, 9, '2026-09-12 10:37:00', 'Reavaliação: Mau hálito e tártaro', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 12.51, 38.3, NULL, '2026-09-12 14:23:00'),
(403, 39, 756, 7, '2026-09-09 14:34:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 3.99, 39.0, NULL, '2026-09-09 18:00:00'),
(404, 39, 818, 7, '2026-09-29 09:03:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.90, 38.3, NULL, '2026-09-29 12:50:00'),
(405, 39, 819, 7, '2026-09-26 08:41:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.93, 38.3, NULL, '2026-09-26 12:05:00'),
(406, 39, 821, 8, '2026-09-21 11:03:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 3.88, 38.4, NULL, '2026-09-21 14:46:00'),
(407, 39, 822, 8, '2026-09-19 11:08:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 4.02, 39.2, NULL, '2026-09-19 14:52:00'),
(408, 40, 758, 8, '2026-09-11 13:09:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 3.64, 38.1, NULL, '2026-09-11 16:34:00'),
(409, 40, 759, 7, '2026-09-08 15:03:00', 'Reavaliação: Tosse persistente', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.64, 39.2, NULL, '2026-09-08 18:53:00'),
(410, 41, 761, 7, '2026-09-14 14:07:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.14, 37.1, NULL, '2026-09-14 17:55:00'),
(411, 42, 762, 9, '2026-09-08 09:10:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.02, 38.5, NULL, '2026-09-08 12:41:00'),
(412, 43, 763, 7, '2026-09-19 09:05:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.86, 39.0, NULL, '2026-09-19 12:45:00'),
(413, 43, 764, 7, '2026-09-14 10:08:00', 'Reavaliação: Tosse persistente', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 7.83, 38.0, NULL, '2026-09-14 13:48:00'),
(414, 44, 766, 9, '2026-09-11 09:36:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 6.96, 38.4, NULL, '2026-09-11 13:13:00'),
(415, 44, 824, 7, '2026-09-26 08:12:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 6.72, 38.6, NULL, '2026-09-26 11:44:00'),
(416, 44, 825, 7, '2026-09-25 16:09:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 6.82, 39.1, NULL, '2026-09-25 19:33:00'),
(417, 44, 826, 7, '2026-09-23 16:07:00', 'Dificuldade para urinar', 'Suspeita de cistite idiopática felina', 'Aumento da ingestão de água, analgesia e exames.', 6.88, 38.4, NULL, '2026-09-23 19:31:00'),
(418, 45, 828, 7, '2026-09-23 11:03:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.01, 38.4, NULL, '2026-09-23 14:42:00'),
(419, 47, 768, 7, '2026-09-19 09:33:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.03, 41.2, NULL, '2026-09-19 13:20:00'),
(420, 47, 769, 8, '2026-09-17 13:36:00', 'Queda de penas', 'Muda fisiológica ou dermatopatia', 'Suplementação e ajuste de manejo.', 0.03, 40.4, NULL, '2026-09-17 17:11:00'),
(421, 47, 831, 8, '2026-09-28 13:08:00', 'Reavaliação: Queda de penas', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.03, 40.8, NULL, '2026-09-28 16:35:00'),
(422, 48, 770, 7, '2026-09-10 14:11:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.53, 38.0, NULL, '2026-09-10 17:49:00'),
(423, 48, 832, 7, '2026-10-01 16:09:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 3.42, 38.5, NULL, '2026-10-01 19:46:00'),
(424, 49, 771, 7, '2026-09-18 17:06:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.97, 38.0, NULL, '2026-09-18 20:47:00'),
(425, 49, 772, 9, '2026-09-04 14:10:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.96, 37.0, NULL, '2026-09-04 17:51:00'),
(426, 49, 834, 7, '2026-09-28 11:34:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.97, 37.0, NULL, '2026-09-28 15:19:00'),
(427, 50, 835, 9, '2026-09-23 14:35:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 38.05, 38.9, NULL, '2026-09-23 18:15:00'),
(428, 50, 836, 7, '2026-09-22 14:03:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 39.32, 38.3, NULL, '2026-09-22 17:30:00'),
(442, 15, 797, 8, '2026-10-03 09:42:00', 'Queda de penas', 'Muda fisiológica ou dermatopatia', 'Suplementação e ajuste de manejo.', 0.12, 41.3, NULL, '2026-10-03 13:11:00'),
(443, 15, 860, 8, '2026-10-12 09:06:00', 'Reavaliação: Queda de penas', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.12, 41.7, NULL, '2026-10-12 12:51:00'),
(444, 16, 861, 9, '2026-10-13 16:06:00', 'Reavaliação: Perda de peso', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 22.96, 38.0, NULL, '2026-10-13 19:43:00'),
(445, 16, 862, 7, '2026-10-08 17:39:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.56, 38.6, NULL, '2026-10-08 21:07:00'),
(446, 24, 863, 7, '2026-10-07 15:10:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 33.00, 38.3, NULL, '2026-10-07 18:46:00'),
(447, 27, 866, 9, '2026-10-08 10:07:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.26, 38.5, NULL, '2026-10-08 13:46:00'),
(448, 27, 867, 7, '2026-10-05 13:08:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.14, 38.7, NULL, '2026-10-05 16:41:00'),
(449, 28, 868, 8, '2026-10-14 14:41:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 20.45, 39.2, NULL, '2026-10-14 18:17:00'),
(450, 28, 870, 7, '2026-10-03 10:38:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 19.51, 38.3, NULL, '2026-10-03 14:09:00'),
(451, 36, 872, 9, '2026-10-13 15:06:00', 'Reavaliação: Claudicação (manca de uma pata)', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 6.82, 38.5, NULL, '2026-10-13 18:42:00'),
(452, 36, 873, 8, '2026-10-07 14:37:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 6.74, 39.8, NULL, '2026-10-07 18:23:00'),
(453, 36, 874, 9, '2026-10-06 15:07:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 6.95, 38.8, NULL, '2026-10-06 18:55:00'),
(454, 39, 875, 8, '2026-10-13 15:12:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 3.84, 38.8, NULL, '2026-10-13 18:41:00'),
(455, 41, 877, 7, '2026-10-08 10:04:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.14, 36.9, NULL, '2026-10-08 13:54:00'),
(456, 41, 878, 8, '2026-10-06 10:42:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.14, 37.8, NULL, '2026-10-06 14:16:00'),
(457, 43, 879, 9, '2026-10-03 10:34:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 8.01, 38.6, NULL, '2026-10-03 14:05:00'),
(458, 46, 880, 8, '2026-10-08 10:35:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 14.54, 38.8, NULL, '2026-10-08 14:17:00'),
(459, 47, 881, 7, '2026-10-12 13:34:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.03, 40.7, NULL, '2026-10-12 17:13:00'),
(460, 48, 883, 9, '2026-10-13 13:40:00', 'Reavaliação: Ferida na pata', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.44, 38.6, NULL, '2026-10-13 17:21:00'),
(461, 48, 884, 7, '2026-10-07 08:38:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 3.54, 38.4, NULL, '2026-10-07 12:14:00'),
(462, 48, 885, 9, '2026-10-05 11:12:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 3.60, 39.2, NULL, '2026-10-05 14:49:00'),
(463, 50, 886, 7, '2026-10-10 09:36:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 39.49, 39.2, NULL, '2026-10-10 13:19:00'),
(473, 38, 897, 7, '2026-01-05 08:36:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.11, 38.7, NULL, '2026-01-05 12:19:00'),
(474, 16, 905, 9, '2026-01-09 14:06:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 23.82, 40.0, NULL, '2026-01-09 17:34:00'),
(475, 49, 928, 7, '2026-01-12 14:42:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.95, 37.4, NULL, '2026-01-12 18:12:00'),
(476, 28, 903, 7, '2026-01-19 17:09:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.49, 38.7, NULL, '2026-01-19 20:37:00'),
(477, 49, 927, 7, '2026-01-24 10:39:00', 'Reavaliação: Espirros e secreção nasal', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.98, 38.0, NULL, '2026-01-24 14:09:00'),
(478, 36, 918, 7, '2026-01-27 14:36:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 6.88, 38.2, NULL, '2026-01-27 18:02:00'),
(479, 37, 914, 7, '2026-01-29 09:35:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.42, 38.9, NULL, '2026-01-29 13:14:00'),
(480, 25, 912, 7, '2026-01-30 16:05:00', 'Reavaliação: Bolas de pelo e constipação', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 4.15, 38.5, NULL, '2026-01-30 19:47:00'),
(481, 27, 922, 9, '2026-02-02 13:37:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.12, 38.8, NULL, '2026-02-02 17:05:00'),
(482, 46, 909, 9, '2026-02-05 11:40:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 14.20, 39.0, NULL, '2026-02-05 15:00:00'),
(483, 51, 920, 7, '2026-02-05 14:07:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 4.88, 40.0, NULL, '2026-02-05 17:37:00'),
(484, 50, 902, 7, '2026-02-10 15:39:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 38.59, 38.4, NULL, '2026-02-10 19:23:00'),
(485, 36, 916, 7, '2026-02-11 16:41:00', 'Reavaliação: Alergia nos olhos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 6.85, 39.1, NULL, '2026-02-11 20:02:00'),
(486, 48, 893, 7, '2026-02-12 11:05:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.50, 39.0, NULL, '2026-02-12 14:52:00'),
(487, 38, 895, 9, '2026-02-16 08:07:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 12.73, 38.4, NULL, '2026-02-16 11:34:00'),
(488, 27, 921, 9, '2026-02-16 13:34:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 3.17, 38.9, NULL, '2026-02-16 17:12:00'),
(489, 16, 904, 9, '2026-02-19 16:10:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 23.25, 38.4, NULL, '2026-02-19 19:32:00'),
(490, 42, 930, 8, '2026-02-23 15:35:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 7.15, 38.3, NULL, '2026-02-23 19:07:00'),
(491, 38, 894, 8, '2026-02-24 11:05:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 12.41, 38.6, NULL, '2026-02-24 14:41:00'),
(492, 47, 915, 8, '2026-02-26 08:39:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.03, 40.4, NULL, '2026-02-26 12:25:00'),
(493, 43, 898, 8, '2026-02-26 09:06:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 7.76, 38.4, NULL, '2026-02-26 12:49:00'),
(494, 42, 929, 8, '2026-03-02 17:11:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 7.00, 38.9, NULL, '2026-03-02 20:36:00'),
(495, 46, 907, 7, '2026-03-05 16:41:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.43, 38.7, NULL, '2026-03-05 20:24:00'),
(496, 25, 977, 7, '2026-03-06 15:08:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.27, 39.0, NULL, '2026-03-06 18:53:00'),
(497, 45, 980, 7, '2026-03-09 14:34:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.04, 38.4, NULL, '2026-03-09 18:23:00'),
(498, 48, 958, 7, '2026-03-10 09:06:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 3.60, 39.1, NULL, '2026-03-10 12:45:00'),
(499, 51, 984, 9, '2026-03-11 14:04:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 4.70, 38.3, NULL, '2026-03-11 17:42:00'),
(500, 25, 976, 9, '2026-03-16 14:38:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.08, 38.5, NULL, '2026-03-16 18:01:00'),
(501, 15, 957, 7, '2026-03-18 17:04:00', 'Penas arrepiadas e apatia', 'Quadro inespecífico, suspeita infecciosa', 'Aquecimento, suporte e exames.', 0.12, 40.6, NULL, '2026-03-18 20:45:00'),
(502, 42, 993, 7, '2026-03-19 09:06:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 7.28, 38.5, NULL, '2026-03-19 12:52:00'),
(503, 23, 955, 9, '2026-03-20 16:07:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.50, 38.4, NULL, '2026-03-20 19:44:00'),
(504, 25, 975, 7, '2026-03-23 11:06:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.24, 38.6, NULL, '2026-03-23 14:39:00'),
(505, 51, 983, 9, '2026-03-23 17:03:00', 'Reavaliação: Ferida na pata', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 4.69, 38.0, NULL, '2026-03-23 20:39:00'),
(506, 42, 992, 9, '2026-03-24 14:06:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.15, 38.7, NULL, '2026-03-24 17:32:00'),
(507, 47, 982, 9, '2026-03-26 14:35:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.03, 41.6, NULL, '2026-03-26 18:09:00'),
(508, 42, 991, 7, '2026-03-28 08:37:00', 'Reavaliação: Alergia nos olhos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 7.17, 38.1, NULL, '2026-03-28 12:13:00'),
(509, 24, 985, 9, '2026-03-31 15:38:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 32.19, 38.4, NULL, '2026-03-31 19:14:00'),
(510, 43, 962, 7, '2026-04-01 17:33:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 8.14, 39.1, NULL, '2026-04-01 21:00:00'),
(511, 46, 974, 8, '2026-04-03 10:36:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.50, 38.8, NULL, '2026-04-03 14:23:00'),
(512, 16, 969, 7, '2026-04-07 10:06:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 23.25, 38.9, NULL, '2026-04-07 13:50:00'),
(513, 43, 961, 7, '2026-04-08 16:12:00', 'Reavaliação: Queda de pelo', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 7.83, 38.8, NULL, '2026-04-08 19:54:00'),
(514, 15, 956, 8, '2026-04-08 17:37:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 40.3, NULL, '2026-04-08 21:15:00'),
(515, 45, 978, 9, '2026-04-11 09:03:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.07, 38.2, NULL, '2026-04-11 12:44:00'),
(516, 46, 973, 8, '2026-04-14 09:42:00', 'Reavaliação: Queda de pelo', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 14.23, 38.2, NULL, '2026-04-14 13:23:00'),
(517, 46, 972, 9, '2026-04-15 15:10:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 14.21, 38.6, NULL, '2026-04-15 18:44:00'),
(518, 16, 966, 7, '2026-04-15 16:04:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 23.90, 38.9, NULL, '2026-04-15 19:31:00'),
(519, 42, 988, 7, '2026-04-17 14:41:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.41, 38.5, NULL, '2026-04-17 18:13:00'),
(520, 28, 965, 7, '2026-04-18 11:07:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 20.21, 39.9, NULL, '2026-04-18 14:42:00'),
(521, 46, 1040, 8, '2026-04-22 09:40:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 14.06, 38.6, NULL, '2026-04-22 13:20:00'),
(522, 25, 1043, 8, '2026-04-23 16:09:00', 'Bolas de pelo e constipação', 'Tricobezoar leve', 'Laxante, malte e escovação frequente.', 4.14, 38.9, NULL, '2026-04-23 19:55:00'),
(536, 24, 1056, 8, '2026-04-25 08:38:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 32.40, 39.1, NULL, '2026-04-25 12:15:00'),
(537, 28, 1031, 7, '2026-04-25 10:11:00', 'Reavaliação: Febre', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 19.42, 39.2, NULL, '2026-04-25 13:43:00'),
(538, 46, 1039, 9, '2026-04-28 08:03:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 13.96, 39.0, NULL, '2026-04-28 11:30:00'),
(539, 36, 1048, 8, '2026-04-29 13:04:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.72, 38.7, NULL, '2026-04-29 16:37:00'),
(540, 24, 1055, 7, '2026-04-30 08:08:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 32.19, 38.7, NULL, '2026-04-30 11:51:00'),
(541, 50, 1030, 9, '2026-05-02 11:05:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 38.15, 39.1, NULL, '2026-05-02 14:45:00'),
(542, 16, 1035, 7, '2026-05-04 08:07:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 23.92, 38.6, NULL, '2026-05-04 11:44:00'),
(543, 44, 1052, 7, '2026-05-06 08:39:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.84, 39.1, NULL, '2026-05-06 12:17:00'),
(544, 43, 1025, 9, '2026-05-07 14:06:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 7.86, 38.7, NULL, '2026-05-07 17:49:00'),
(545, 24, 1054, 7, '2026-05-11 17:42:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 32.87, 38.6, NULL, '2026-05-11 21:08:00'),
(546, 45, 1046, 7, '2026-05-12 14:10:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 3.12, 39.1, NULL, '2026-05-12 17:44:00'),
(547, 44, 1051, 8, '2026-05-18 15:04:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 6.64, 38.1, NULL, '2026-05-18 18:47:00'),
(548, 16, 1033, 7, '2026-05-19 13:10:00', 'Reavaliação: Pulgas e carrapatos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 23.91, 38.1, NULL, '2026-05-19 16:49:00'),
(549, 46, 1038, 7, '2026-05-21 09:34:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 14.06, 39.1, NULL, '2026-05-21 13:00:00'),
(550, 38, 1024, 9, '2026-05-22 10:05:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.69, 38.9, NULL, '2026-05-22 13:55:00'),
(551, 23, 1017, 9, '2026-05-23 10:39:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 27.34, 38.7, NULL, '2026-05-23 14:20:00'),
(552, 39, 1044, 7, '2026-05-26 14:09:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 3.97, 38.6, NULL, '2026-05-26 17:37:00'),
(553, 51, 1050, 8, '2026-05-27 17:06:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 4.71, 38.3, NULL, '2026-05-27 20:40:00'),
(554, 51, 1049, 9, '2026-05-30 09:37:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.77, 38.8, NULL, '2026-05-30 13:12:00'),
(555, 38, 1023, 7, '2026-05-30 10:41:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 12.07, 38.5, NULL, '2026-05-30 14:21:00'),
(556, 45, 1045, 8, '2026-06-01 15:11:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 3.01, 38.9, NULL, '2026-06-01 18:55:00'),
(557, 44, 1112, 8, '2026-06-01 16:35:00', 'Reavaliação: Pulgas e carrapatos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 6.85, 38.3, NULL, '2026-06-01 20:09:00'),
(558, 24, 1118, 8, '2026-06-03 16:07:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 32.24, 38.9, NULL, '2026-06-03 19:47:00'),
(559, 16, 1098, 8, '2026-06-03 16:39:00', 'Reavaliação: Alergia nos olhos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 23.22, 38.9, NULL, '2026-06-03 20:22:00'),
(560, 25, 1102, 7, '2026-06-04 08:34:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 4.15, 38.9, NULL, '2026-06-04 12:16:00'),
(561, 44, 1111, 8, '2026-06-04 17:38:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 6.64, 39.0, NULL, '2026-06-04 21:14:00'),
(562, 51, 1110, 7, '2026-06-05 16:03:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 4.73, 40.2, NULL, '2026-06-05 19:38:00'),
(563, 24, 1117, 9, '2026-06-06 09:05:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 32.30, 38.9, NULL, '2026-06-06 12:45:00'),
(564, 23, 1082, 9, '2026-06-06 11:08:00', 'Reavaliação: Mau hálito e tártaro', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 28.53, 38.8, NULL, '2026-06-06 14:35:00'),
(565, 38, 1085, 7, '2026-06-08 09:33:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 12.46, 38.2, NULL, '2026-06-08 13:15:00'),
(566, 24, 1116, 7, '2026-06-09 08:40:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 31.53, 38.2, NULL, '2026-06-09 12:05:00'),
(567, 28, 1095, 7, '2026-06-09 16:12:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 19.76, 38.5, NULL, '2026-06-09 19:33:00'),
(568, 16, 1097, 7, '2026-06-10 11:42:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.62, 38.8, NULL, '2026-06-10 15:16:00'),
(569, 40, 1099, 7, '2026-06-11 09:09:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.60, 39.1, NULL, '2026-06-11 12:51:00'),
(570, 43, 1089, 9, '2026-06-12 14:38:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 8.06, 38.4, NULL, '2026-06-12 18:00:00'),
(571, 50, 1091, 8, '2026-06-13 11:37:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 39.13, 38.2, NULL, '2026-06-13 15:25:00'),
(572, 51, 1109, 7, '2026-06-15 08:12:00', 'Reavaliação: Febre', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 4.93, 38.7, NULL, '2026-06-15 11:36:00'),
(573, 28, 1094, 7, '2026-06-15 16:42:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 19.48, 38.5, NULL, '2026-06-15 20:06:00'),
(574, 45, 1104, 8, '2026-06-16 08:37:00', 'Reavaliação: Pulgas e carrapatos', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.13, 38.1, NULL, '2026-06-16 12:18:00'),
(575, 23, 1081, 9, '2026-06-17 09:04:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.79, 38.8, NULL, '2026-06-17 12:45:00'),
(576, 28, 1093, 7, '2026-06-18 16:40:00', 'Reavaliação: Ferida na pata', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 19.51, 38.0, NULL, '2026-06-18 20:12:00'),
(577, 25, 1101, 8, '2026-06-19 15:12:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.27, 39.1, NULL, '2026-06-19 18:31:00'),
(578, 51, 1108, 7, '2026-06-20 09:04:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.93, 38.6, NULL, '2026-06-20 12:52:00'),
(579, 49, 1119, 7, '2026-06-24 11:09:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 0.95, 38.5, NULL, '2026-06-24 14:33:00'),
(580, 24, 1114, 9, '2026-06-25 15:10:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 31.58, 39.1, NULL, '2026-06-25 18:41:00'),
(581, 43, 1087, 9, '2026-06-29 17:38:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 7.97, 38.1, NULL, '2026-06-29 21:06:00'),
(582, 43, 1086, 8, '2026-06-30 17:36:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.84, 38.3, NULL, '2026-06-30 21:16:00'),
(583, 16, 1096, 9, '2026-07-01 14:09:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.96, 38.9, NULL, '2026-07-01 17:52:00'),
(584, 28, 1092, 8, '2026-07-01 14:38:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 19.91, 39.1, NULL, '2026-07-01 18:16:00'),
(585, 27, 1113, 7, '2026-07-03 09:06:00', 'Tosse persistente', 'Traqueobronquite', 'Medicação sintomática, repouso e reavaliação.', 3.14, 39.1, NULL, '2026-07-03 12:50:00'),
(599, 15, 1083, 7, '2026-07-03 16:07:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.12, 41.0, NULL, '2026-07-03 19:37:00'),
(600, 46, 1100, 8, '2026-07-04 08:09:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 14.13, 38.7, NULL, '2026-07-04 11:33:00'),
(601, 36, 1105, 8, '2026-07-04 09:40:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.68, 38.0, NULL, '2026-07-04 13:22:00'),
(602, 26, 1143, 7, '2026-07-04 11:42:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 0.89, 36.9, NULL, '2026-07-04 15:03:00'),
(603, 46, 1157, 9, '2026-07-08 11:03:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.12, 38.3, NULL, '2026-07-08 14:49:00'),
(604, 24, 1180, 9, '2026-07-08 15:04:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 31.98, 38.9, NULL, '2026-07-08 18:52:00'),
(605, 38, 1148, 8, '2026-07-09 09:34:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.22, 39.1, NULL, '2026-07-09 13:17:00'),
(606, 27, 1177, 9, '2026-07-10 11:36:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.19, 38.2, NULL, '2026-07-10 15:08:00'),
(607, 27, 1176, 9, '2026-07-11 10:05:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.12, 38.4, NULL, '2026-07-11 13:41:00'),
(608, 27, 1175, 7, '2026-07-13 08:08:00', 'Reavaliação: Tosse persistente', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.27, 38.4, NULL, '2026-07-13 11:37:00'),
(609, 41, 1152, 8, '2026-07-15 16:37:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.14, 38.0, NULL, '2026-07-15 20:11:00'),
(610, 27, 1174, 7, '2026-07-16 14:08:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 3.25, 38.3, NULL, '2026-07-16 17:53:00'),
(611, 45, 1163, 8, '2026-07-17 08:11:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 3.19, 38.0, NULL, '2026-07-17 11:41:00'),
(612, 25, 1158, 8, '2026-07-18 10:41:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 4.14, 38.8, NULL, '2026-07-18 14:18:00'),
(613, 38, 1146, 7, '2026-07-22 14:05:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.33, 39.2, NULL, '2026-07-22 17:42:00'),
(614, 27, 1172, 7, '2026-07-23 13:35:00', 'Reavaliação: Alergia nos olhos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.15, 38.5, NULL, '2026-07-23 17:15:00'),
(615, 27, 1171, 7, '2026-07-25 08:38:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.15, 38.9, NULL, '2026-07-25 12:15:00'),
(616, 43, 1151, 7, '2026-07-25 09:36:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 8.09, 38.7, NULL, '2026-07-25 13:18:00'),
(617, 39, 1162, 7, '2026-07-25 10:34:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 3.94, 38.1, NULL, '2026-07-25 14:05:00'),
(618, 49, 1181, 7, '2026-07-30 15:09:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.97, 38.5, NULL, '2026-07-30 18:47:00'),
(619, 51, 1167, 9, '2026-08-01 10:03:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 4.82, 38.3, NULL, '2026-08-01 13:46:00'),
(620, 47, 1165, 7, '2026-08-03 16:35:00', 'Penas arrepiadas e apatia', 'Quadro inespecífico, suspeita infecciosa', 'Aquecimento, suporte e exames.', 0.03, 41.5, NULL, '2026-08-03 20:25:00'),
(621, 28, 1153, 9, '2026-08-04 08:42:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 19.98, 38.6, NULL, '2026-08-04 12:01:00'),
(622, 39, 1161, 7, '2026-08-04 16:05:00', 'Reavaliação: Alergia nos olhos', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.97, 38.2, NULL, '2026-08-04 19:36:00'),
(623, 37, 1164, 9, '2026-08-06 13:11:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.30, 38.6, NULL, '2026-08-06 16:36:00'),
(624, 44, 1168, 8, '2026-08-06 16:07:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.72, 39.2, NULL, '2026-08-06 19:43:00'),
(625, 49, 1243, 7, '2026-08-11 09:04:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.96, 37.1, NULL, '2026-08-11 12:44:00'),
(626, 47, 1231, 7, '2026-08-12 09:05:00', 'Reavaliação: Penas arrepiadas e apatia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.03, 41.9, NULL, '2026-08-12 12:55:00'),
(627, 41, 1218, 9, '2026-08-12 15:12:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.14, 37.2, NULL, '2026-08-12 18:50:00'),
(628, 24, 1241, 8, '2026-08-12 15:37:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 33.16, 39.0, NULL, '2026-08-12 19:23:00'),
(629, 36, 1233, 7, '2026-08-13 08:06:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 6.93, 38.6, NULL, '2026-08-13 11:43:00'),
(630, 28, 1219, 9, '2026-08-15 10:05:00', 'Reavaliação: Falta de apetite', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 19.84, 38.9, NULL, '2026-08-15 13:50:00'),
(631, 38, 1215, 7, '2026-08-15 11:35:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.65, 38.4, NULL, '2026-08-15 15:06:00'),
(632, 40, 1221, 9, '2026-08-18 10:08:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 3.65, 38.2, NULL, '2026-08-18 13:55:00'),
(633, 38, 1214, 7, '2026-08-18 17:40:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.28, 38.7, NULL, '2026-08-18 21:13:00'),
(634, 47, 1230, 7, '2026-08-21 16:05:00', 'Corte de unhas', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.03, 41.7, NULL, '2026-08-21 19:40:00'),
(635, 27, 1239, 8, '2026-08-24 09:12:00', 'Reavaliação: Perda de peso', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.18, 38.5, NULL, '2026-08-24 12:50:00'),
(636, 24, 1240, 8, '2026-08-27 17:38:00', 'Reavaliação: Vômito e diarreia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 33.40, 38.7, NULL, '2026-08-27 21:07:00'),
(637, 48, 1213, 7, '2026-08-28 11:09:00', 'Mau hálito e tártaro', 'Doença periodontal leve', 'Higiene oral; avaliar profilaxia odontológica.', 3.58, 38.6, NULL, '2026-08-28 14:35:00'),
(638, 26, 1208, 9, '2026-09-01 16:33:00', 'Dentes crescidos', 'Má oclusão dentária', 'Desgaste dentário e dieta rica em fibras.', 0.93, 37.6, NULL, '2026-09-01 20:05:00'),
(639, 41, 1217, 8, '2026-09-01 17:04:00', 'Reavaliação: Falta de apetite', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.14, 37.4, NULL, '2026-09-01 20:33:00'),
(640, 45, 1228, 8, '2026-09-02 16:39:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.09, 39.1, NULL, '2026-09-02 20:23:00'),
(641, 46, 1222, 9, '2026-09-04 10:11:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 14.61, 38.2, NULL, '2026-09-04 13:39:00');
INSERT INTO `prontuarios` (`id_prontuario`, `id_pet`, `id_consulta`, `id_funcionario`, `data_atendimento`, `queixa`, `diagnostico`, `tratamento`, `peso`, `temperatura`, `observacoes`, `data_criacao`) VALUES
(642, 15, 1210, 9, '2026-09-04 13:06:00', 'Penas arrepiadas e apatia', 'Quadro inespecífico, suspeita infecciosa', 'Aquecimento, suporte e exames.', 0.12, 42.0, NULL, '2026-09-04 16:49:00'),
(643, 26, 1207, 8, '2026-09-08 15:36:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 0.89, 37.6, NULL, '2026-09-08 19:10:00'),
(644, 48, 1211, 7, '2026-09-09 16:06:00', 'Reavaliação: Mau hálito e tártaro', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 3.59, 39.2, NULL, '2026-09-09 19:37:00'),
(645, 26, 1206, 8, '2026-09-10 09:42:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.91, 38.5, NULL, '2026-09-10 13:20:00'),
(646, 37, 1294, 7, '2026-09-11 09:42:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.32, 38.7, NULL, '2026-09-11 13:21:00'),
(647, 51, 1296, 9, '2026-09-12 09:07:00', 'Reavaliação: Perda de peso', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 4.80, 39.2, NULL, '2026-09-12 12:33:00'),
(648, 50, 1276, 8, '2026-09-15 11:03:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 37.99, 38.6, NULL, '2026-09-15 14:47:00'),
(662, 16, 1281, 7, '2026-09-17 17:03:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 23.53, 38.7, NULL, '2026-09-17 20:39:00'),
(663, 45, 1291, 9, '2026-09-18 09:36:00', 'Ferida na pata', 'Lesão cutânea traumática', 'Limpeza, curativo e acompanhamento da cicatrização.', 3.08, 38.8, NULL, '2026-09-18 13:11:00'),
(664, 24, 1307, 8, '2026-09-22 08:11:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 33.42, 39.9, NULL, '2026-09-22 11:53:00'),
(665, 44, 1300, 7, '2026-09-22 16:11:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.64, 38.0, NULL, '2026-09-22 19:53:00'),
(666, 28, 1279, 8, '2026-09-26 08:07:00', 'Febre', 'Processo infeccioso inespecífico', 'Hidratação, medicação de suporte e exames complementares.', 19.71, 39.8, NULL, '2026-09-26 11:33:00'),
(667, 50, 1275, 8, '2026-09-26 10:10:00', 'Reavaliação: Queda de pelo', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 39.32, 39.2, NULL, '2026-09-26 13:38:00'),
(668, 44, 1299, 9, '2026-09-30 08:08:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 6.78, 38.3, NULL, '2026-09-30 11:55:00'),
(669, 49, 1308, 9, '2026-10-05 17:41:00', 'Avaliação de peso e nutrição', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 0.95, 37.1, NULL, '2026-10-05 21:22:00'),
(670, 39, 1288, 9, '2026-10-06 14:38:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 3.79, 39.2, NULL, '2026-10-06 18:07:00'),
(671, 44, 1297, 7, '2026-10-08 09:39:00', 'Reavaliação: Vômito e diarreia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 6.98, 38.9, NULL, '2026-10-08 13:07:00'),
(672, 51, 1295, 7, '2026-10-08 13:10:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.93, 38.0, NULL, '2026-10-08 16:40:00'),
(673, 24, 1305, 8, '2026-10-08 14:35:00', 'Reavaliação: Febre', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 33.34, 38.1, NULL, '2026-10-08 18:25:00'),
(674, 40, 1284, 8, '2026-10-08 16:03:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 3.66, 38.8, NULL, '2026-10-08 19:32:00'),
(675, 46, 1285, 9, '2026-10-12 09:11:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 14.10, 38.9, NULL, '2026-10-12 12:36:00'),
(676, 40, 1283, 9, '2026-10-12 16:36:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.69, 38.2, NULL, '2026-10-12 20:13:00'),
(677, 43, 1274, 9, '2026-10-12 17:38:00', 'Orientação de alimentação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.71, 38.7, NULL, '2026-10-12 21:03:00'),
(678, 28, 1346, 8, '2026-10-19 08:03:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 19.87, 39.2, NULL, '2026-10-19 11:36:00'),
(679, 27, 1366, 7, '2026-10-19 09:07:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 3.12, 38.9, NULL, '2026-10-19 12:37:00'),
(680, 23, 1334, 7, '2026-10-19 10:11:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 28.73, 38.9, NULL, '2026-10-19 13:37:00'),
(681, 16, 1349, 7, '2026-10-19 15:03:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.81, 38.4, NULL, '2026-10-19 18:38:00'),
(682, 50, 1343, 9, '2026-10-22 09:09:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 37.58, 38.5, NULL, '2026-10-22 12:35:00'),
(683, 28, 1345, 9, '2026-10-22 14:07:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 20.58, 39.1, NULL, '2026-10-22 17:49:00'),
(684, 44, 1363, 9, '2026-10-23 17:42:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.78, 38.6, NULL, '2026-10-23 21:23:00'),
(685, 25, 1358, 7, '2026-10-26 11:36:00', 'Revisão anual', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 4.09, 38.0, NULL, '2026-10-26 15:04:00'),
(686, 15, 1336, 7, '2026-10-26 16:33:00', 'Falta de apetite', 'Hiporexia, causa a esclarecer', 'Monitoramento, ajuste alimentar e exames de rotina.', 0.12, 41.6, NULL, '2026-10-26 20:14:00'),
(687, 16, 1348, 8, '2026-10-28 17:41:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.81, 38.5, NULL, '2026-10-28 21:06:00'),
(688, 27, 1365, 7, '2026-10-29 16:11:00', 'Reavaliação: Vômito e diarreia', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 3.24, 38.6, NULL, '2026-10-29 19:39:00'),
(689, 25, 1357, 8, '2026-10-30 10:03:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 4.12, 38.3, NULL, '2026-10-30 13:42:00'),
(690, 27, 1364, 8, '2026-11-02 08:11:00', 'Avaliação odontológica', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 3.15, 38.4, NULL, '2026-11-02 11:50:00'),
(691, 25, 1356, 8, '2026-11-02 11:38:00', 'Alergia nos olhos', 'Conjuntivite alérgica', 'Limpeza ocular e colírio prescrito; evitar poeira e fumaça.', 4.28, 38.0, NULL, '2026-11-02 15:15:00'),
(692, 42, 1370, 9, '2026-11-02 16:38:00', 'Claudicação (manca de uma pata)', 'Contusão/lesão articular leve', 'Anti-inflamatório, repouso e restrição de exercícios por 7 dias.', 7.23, 38.1, NULL, '2026-11-02 20:14:00'),
(693, 44, 1362, 9, '2026-11-09 10:33:00', 'Vermifugação', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 6.67, 38.1, NULL, '2026-11-09 14:16:00'),
(694, 25, 1355, 7, '2026-11-09 11:38:00', 'Pulgas e carrapatos', 'Infestação por ectoparasitas', 'Antiparasitário e controle ambiental.', 4.15, 38.5, NULL, '2026-11-09 15:17:00'),
(695, 15, 1335, 7, '2026-11-10 16:34:00', 'Reavaliação: Falta de apetite', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 0.12, 40.5, NULL, '2026-11-10 20:00:00'),
(696, 47, 1360, 7, '2026-11-10 17:40:00', 'Penas arrepiadas e apatia', 'Quadro inespecífico, suspeita infecciosa', 'Aquecimento, suporte e exames.', 0.03, 41.2, NULL, '2026-11-10 21:22:00'),
(697, 38, 1338, 7, '2026-11-12 16:37:00', 'Corte de unhas e limpeza de ouvidos', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.47, 38.8, NULL, '2026-11-12 20:11:00'),
(698, 42, 1368, 7, '2026-11-13 14:34:00', 'Aplicação de antiparasitário', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 7.23, 38.6, NULL, '2026-11-13 18:03:00'),
(699, 50, 1406, 8, '2026-11-14 10:39:00', 'Reavaliação: Coceira e vermelhidão na pele', 'Boa evolução clínica', 'Manter a conduta até o fim do tratamento; alta clínica se sem recidiva.', 37.44, 38.5, NULL, '2026-11-14 14:25:00'),
(700, 50, 1405, 8, '2026-11-16 16:36:00', 'Dor no ouvido', 'Otite externa', 'Limpeza auricular e medicação otológica por 7 dias.', 38.26, 38.3, NULL, '2026-11-16 20:07:00'),
(701, 49, 1427, 7, '2026-11-18 15:33:00', 'Espirros e secreção nasal', 'Infecção de vias aéreas superiores', 'Medicação de suporte, manejo ambiental e reavaliação.', 0.94, 38.5, NULL, '2026-11-18 19:06:00'),
(702, 45, 1416, 7, '2026-11-18 17:03:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 3.19, 38.1, NULL, '2026-11-18 20:49:00'),
(703, 38, 1403, 7, '2026-11-19 08:41:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 12.48, 38.7, NULL, '2026-11-19 12:19:00'),
(704, 23, 1400, 7, '2026-11-19 16:03:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 28.17, 38.6, NULL, '2026-11-19 19:31:00'),
(705, 39, 1414, 8, '2026-11-23 08:37:00', 'Coceira e vermelhidão na pele', 'Dermatite alérgica', 'Banho terapêutico, medicação tópica e revisão da dieta.', 3.91, 38.6, NULL, '2026-11-23 12:03:00'),
(706, 23, 1399, 8, '2026-11-23 13:09:00', 'Queda de pelo', 'Dermatopatia, investigar ácaros/fungos', 'Raspado de pele, medicação conforme resultado e higiene do ambiente.', 28.50, 38.2, NULL, '2026-11-23 16:54:00'),
(707, 23, 1397, 8, '2026-11-25 08:09:00', 'Perda de peso', 'Emagrecimento, causa a esclarecer', 'Ajuste nutricional e exames laboratoriais.', 28.44, 39.1, NULL, '2026-11-25 11:49:00'),
(708, 49, 1426, 7, '2026-11-26 11:09:00', 'Reavaliação: Espirros e secreção nasal', 'Melhora parcial', 'Ajuste da medicação e nova reavaliação em 15 dias.', 0.98, 37.5, NULL, '2026-11-26 14:50:00'),
(709, 16, 1411, 7, '2026-11-26 11:40:00', 'Check-up geral', 'Paciente clinicamente saudável', 'Orientações de manejo e acompanhamento periódico.', 23.60, 38.2, NULL, '2026-11-26 15:24:00'),
(710, 16, 1410, 7, '2026-11-27 11:03:00', 'Vômito e diarreia', 'Gastroenterite aguda', 'Dieta leve, hidratação e protetor gástrico; retorno se persistir.', 22.96, 38.8, NULL, '2026-11-27 14:38:00');

-- --------------------------------------------------------

--
-- Estrutura para tabela `protocolos_vacinas`
--

CREATE TABLE `protocolos_vacinas` (
  `id_protocolo` int(11) NOT NULL,
  `nome_vacina` varchar(150) NOT NULL,
  `especie` varchar(50) NOT NULL,
  `fabricante` varchar(150) DEFAULT NULL,
  `idade_minima_semanas` int(11) DEFAULT NULL,
  `idade_maxima_semanas` int(11) DEFAULT NULL,
  `numero_dose` int(11) DEFAULT NULL,
  `intervalo_dias` int(11) NOT NULL,
  `observacoes` text DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 0,
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tokens_recuperacao`
--

CREATE TABLE `tokens_recuperacao` (
  `id_token` int(11) NOT NULL,
  `id_cliente` int(11) DEFAULT NULL,
  `id_funcionario` int(11) DEFAULT NULL,
  `token_hash` varchar(255) NOT NULL,
  `expira_em` datetime NOT NULL,
  `utilizado` tinyint(1) NOT NULL DEFAULT 0,
  `tentativas` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `data_criacao` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `tokens_recuperacao`
--

INSERT INTO `tokens_recuperacao` (`id_token`, `id_cliente`, `id_funcionario`, `token_hash`, `expira_em`, `utilizado`, `tentativas`, `data_criacao`) VALUES
(5, NULL, 11, '$2y$12$BkukRZUguVXAS5cgHyBd/uAdnA/GpU/1f2deFSNbt5b5vyi8UFoZW', '2026-11-30 16:35:25', 1, 0, '2026-11-30 19:20:25'),
(6, 33, NULL, '$2y$12$mkTVWysmccwL5KMkLCMzCeSikvDyymovEIibwDSxKCUPUjyWk7Ig6', '2026-11-30 16:37:39', 1, 0, '2026-11-30 19:22:39'),
(7, 33, NULL, '$2y$12$EDI2wEuqZrnJ9puzBM2.YOtmM4LjtR6BlQ2o/HsoCpGAejAAzNQbq', '2026-11-30 16:38:44', 1, 0, '2026-11-30 19:23:44'),
(8, 33, NULL, '$2y$12$jfIb6E1p/0MLsfxrH7tTfevhoxcoRZgIfZ2ZLzQNpFQbWno.ZkabK', '2026-11-30 16:41:46', 1, 0, '2026-11-30 19:26:46'),
(9, 33, NULL, '$2y$12$vhVo7fJJYO83tFykBkO5CurYXE0oimTh3.fhBdP4GqaQyUOMFsSgu', '2026-11-30 16:45:47', 1, 0, '2026-11-30 19:30:47'),
(10, 33, NULL, '$2y$12$381s5R2Wy/5QIF/y55nhyOoO1UvtaSZnCx/dYrH4b1KNE0LOSTw3m', '2026-11-30 16:47:46', 1, 0, '2026-11-30 19:32:46'),
(11, NULL, 11, '$2y$12$GnSdNbwPpgONRG0i61D41OHe2FcJlYtn4voqi.ni5PeE.kRmr9sOS', '2026-11-30 16:48:21', 0, 0, '2026-11-30 19:33:21'),
(12, 33, NULL, '$2y$12$jyuNldq8sFOvy9dAUseUAu95dpNfcRB5QqR.Gf.UxeVZRS5pBiWn.', '2026-11-30 21:02:57', 1, 0, '2026-11-30 23:47:57'),
(13, 33, NULL, '$2y$10$JQFRzi33I/ELNRAfKGETEup8trqKV7puQLKGdrk84ffD0k1PwvYCq', '2026-12-01 08:03:26', 1, 0, '2026-12-01 10:48:26'),
(14, 33, NULL, '$2y$10$QsBXlpzzUUMYqEv0a0CE4.FRTQuxR4ekSWHHMn0oeRQp5Cx0e41ji', '2026-12-01 09:36:15', 1, 0, '2026-12-01 12:21:15'),
(15, 33, NULL, '$2y$10$z8VBD0Dh1ob5/wC4vGahK.JXFIRVsWh7ScocNkERtDadmSlSr0lf2', '2026-12-01 12:31:32', 1, 0, '2026-12-01 15:16:32');

-- --------------------------------------------------------

--
-- Estrutura para tabela `vacinas`
--

CREATE TABLE `vacinas` (
  `id_vacina` int(11) NOT NULL,
  `id_pet` int(11) NOT NULL,
  `id_consulta` int(11) DEFAULT NULL,
  `id_funcionario` int(11) DEFAULT NULL,
  `nome_vacina` varchar(150) NOT NULL,
  `fabricante` varchar(150) DEFAULT NULL,
  `lote` varchar(100) DEFAULT NULL,
  `data_aplicacao` date NOT NULL,
  `data_proxima_dose` date DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp(),
  `data_proxima_dose_sugerida` date DEFAULT NULL,
  `proxima_dose_confirmada` tinyint(1) NOT NULL DEFAULT 0,
  `observacao_proxima_dose` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Despejando dados para a tabela `vacinas`
--

INSERT INTO `vacinas` (`id_vacina`, `id_pet`, `id_consulta`, `id_funcionario`, `nome_vacina`, `fabricante`, `lote`, `data_aplicacao`, `data_proxima_dose`, `observacoes`, `data_cadastro`, `data_proxima_dose_sugerida`, `proxima_dose_confirmada`, `observacao_proxima_dose`) VALUES
(1, 26, 30, 7, 'V10', NULL, NULL, '2026-10-25', NULL, NULL, '2026-10-25 23:34:29', NULL, 0, NULL),
(2, 26, 32, 9, 'V8', NULL, NULL, '2026-10-25', NULL, NULL, '2026-10-26 00:00:16', NULL, 0, 'Nenhum protocolo ativo corresponde à vacina, espécie, idade e dose.'),
(3, 28, 33, 7, 'V8', NULL, NULL, '2026-10-25', NULL, NULL, '2026-10-26 00:14:37', NULL, 0, 'Nenhum protocolo ativo corresponde à vacina, espécie, idade e dose.'),
(4, 16, 35, 8, 'V10', NULL, NULL, '2026-10-26', NULL, NULL, '2026-10-27 00:20:12', NULL, 0, 'Número da dose não informado; requer avaliação veterinária.'),
(5, 24, 47, 7, 'Giárdia', 'Zoetis', 'L26F7148', '2026-01-09', '2027-01-09', 'Revacinação anual.', '2026-01-09 19:29:00', '2027-01-09', 0, NULL),
(6, 25, 804, 7, 'FeLV', 'Zoetis', 'L24A6574', '2026-09-24', '2027-09-24', NULL, '2026-09-24 12:55:00', '2027-09-24', 0, NULL),
(7, 27, 240, 9, 'Leishmaniose', 'Ceva Saúde Animal', 'L25B1299', '2026-04-08', '2027-04-08', 'Revacinação anual.', '2026-04-08 11:49:00', '2027-04-08', 0, NULL),
(8, 27, 242, 8, 'Giárdia', 'Zoetis', 'L24A4033', '2026-03-31', '2027-03-31', 'Revacinação anual.', '2026-03-31 12:36:00', '2027-03-31', 1, 'Retorno anual combinado com o tutor.'),
(9, 27, 865, 7, 'Antirrábica', 'Boehringer Ingelheim', 'L24F3539', '2026-10-12', '2027-10-12', NULL, '2026-10-12 20:48:00', '2027-10-12', 1, 'Retorno anual combinado com o tutor.'),
(10, 28, 179, 9, 'Giárdia', 'Zoetis', 'L26F6950', '2026-03-16', '2027-03-16', 'Revacinação anual.', '2026-03-16 19:17:00', '2027-03-16', 0, NULL),
(11, 36, 114, 7, 'Giárdia', 'Zoetis', 'L25B8470', '2026-02-25', '2027-02-25', 'Revacinação anual.', '2026-02-25 17:28:00', '2027-02-25', 1, 'Retorno anual combinado com o tutor.'),
(12, 36, 683, 7, 'Leishmaniose', 'Ceva Saúde Animal', 'L25B3372', '2026-08-26', '2027-08-26', NULL, '2026-08-26 19:50:00', '2027-08-26', 0, NULL),
(13, 37, 625, 7, 'FeLV', 'Boehringer Ingelheim', 'L26F2850', '2026-07-31', '2027-07-31', 'Revacinação anual.', '2026-07-31 18:49:00', '2027-07-31', 0, NULL),
(14, 38, 252, 7, 'Leishmaniose', 'Ceva Saúde Animal', 'L25E8567', '2026-04-04', '2027-04-04', 'Revacinação anual.', '2026-04-04 11:58:00', '2027-04-04', 1, 'Retorno anual combinado com o tutor.'),
(15, 39, 58, 9, 'FeLV', 'Zoetis', 'L25B5551', '2026-01-10', '2027-01-10', 'Revacinação anual.', '2026-01-10 13:22:00', '2027-01-10', 0, NULL),
(16, 39, 370, 9, 'V5', 'Boehringer Ingelheim', 'L26E8637', '2026-05-15', '2027-05-15', NULL, '2026-05-15 13:31:00', '2027-05-15', 1, 'Retorno anual combinado com o tutor.'),
(17, 39, 371, 7, 'Antirrábica', 'Zoetis', 'L26C1151', '2026-05-14', '2027-05-14', 'Revacinação anual.', '2026-05-14 20:03:00', '2027-05-14', 1, 'Retorno anual combinado com o tutor.'),
(18, 40, 567, 7, 'FeLV', 'Boehringer Ingelheim', 'L26A9138', '2026-07-08', '2027-07-08', 'Revacinação anual.', '2026-07-08 12:17:00', '2027-07-08', 1, 'Retorno anual combinado com o tutor.'),
(19, 42, 823, 7, 'Giárdia', 'Zoetis', 'L25F1597', '2026-09-30', '2027-09-30', NULL, '2026-09-30 12:15:00', '2027-09-30', 0, NULL),
(20, 44, 126, 7, 'FeLV', 'Zoetis', 'L26A7500', '2026-02-07', '2027-02-07', NULL, '2026-02-07 14:54:00', '2027-02-07', 1, 'Retorno anual combinado com o tutor.'),
(21, 45, 316, 9, 'Antirrábica', 'Ourofino Saúde Animal', 'L25A2996', '2026-05-06', '2027-05-06', NULL, '2026-05-06 17:53:00', '2027-05-06', 0, NULL),
(22, 45, 447, 9, 'FeLV', 'Boehringer Ingelheim', 'L25A3794', '2026-06-13', '2027-06-13', NULL, '2026-06-13 12:51:00', '2027-06-13', 0, NULL),
(23, 46, 66, 7, 'Leishmaniose', 'Ceva Saúde Animal', 'L25F2106', '2026-01-24', '2027-01-24', 'Revacinação anual.', '2026-01-24 12:46:00', '2027-01-24', 0, NULL),
(24, 48, 833, 9, 'Leishmaniose', 'Ceva Saúde Animal', 'L25E5606', '2026-09-21', '2027-09-21', 'Revacinação anual.', '2026-09-21 19:00:00', '2027-09-21', 0, NULL),
(25, 51, 521, 7, 'FeLV', 'Boehringer Ingelheim', 'L24B8114', '2026-06-24', '2027-06-24', 'Revacinação anual.', '2026-06-24 19:45:00', '2027-06-24', 0, NULL),
(36, 38, 896, 8, 'Giárdia', 'Zoetis', 'L26D4838', '2026-01-06', '2027-01-06', NULL, '2026-01-06 16:16:00', '2027-01-06', 1, 'Retorno anual combinado com o tutor.'),
(37, 16, 906, 9, 'Giárdia', 'Zoetis', 'L24B6457', '2026-01-08', '2027-01-08', NULL, '2026-01-08 18:27:00', '2027-01-08', 0, NULL),
(38, 43, 900, 8, 'Leishmaniose', 'Ceva Saúde Animal', 'L25B8349', '2026-02-07', '2027-02-07', 'Revacinação anual.', '2026-02-07 14:29:00', '2027-02-07', 1, 'Retorno anual combinado com o tutor.'),
(39, 24, 986, 8, 'Leishmaniose', 'Ceva Saúde Animal', 'L26E6536', '2026-03-30', '2027-03-30', 'Revacinação anual.', '2026-03-30 18:50:00', '2027-03-30', 0, NULL),
(40, 43, 963, 7, 'Giárdia', 'Zoetis', 'L26A1988', '2026-03-31', '2027-03-31', 'Revacinação anual.', '2026-03-31 16:52:00', '2027-03-31', 1, 'Retorno anual combinado com o tutor.'),
(41, 16, 967, 9, 'Antirrábica', 'Zoetis', 'L24D9021', '2026-04-14', '2027-04-14', 'Revacinação anual.', '2026-04-14 12:07:00', '2027-04-14', 0, NULL),
(42, 50, 1029, 7, 'Antirrábica', 'Ourofino Saúde Animal', 'L25C6117', '2026-05-07', '2027-05-07', NULL, '2026-05-07 18:07:00', '2027-05-07', 1, 'Retorno anual combinado com o tutor.'),
(43, 16, 1034, 7, 'Leishmaniose', 'Ceva Saúde Animal', 'L25D9650', '2026-05-13', '2027-05-13', 'Revacinação anual.', '2026-05-13 17:01:00', '2027-05-13', 1, 'Retorno anual combinado com o tutor.'),
(44, 43, 1090, 7, 'V10', 'MSD Saúde Animal', 'L26B9384', '2026-06-06', '2027-06-06', NULL, '2026-06-06 14:38:00', '2027-06-06', 0, NULL),
(45, 48, 1144, 9, 'Giárdia', 'Zoetis', 'L24F6851', '2026-07-30', '2027-07-30', NULL, '2026-07-30 13:40:00', '2027-07-30', 0, NULL);

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `avisos`
--
ALTER TABLE `avisos`
  ADD PRIMARY KEY (`id_aviso`),
  ADD KEY `idx_avisos_ativo` (`ativo`),
  ADD KEY `idx_avisos_periodo` (`data_inicio`,`data_fim`),
  ADD KEY `fk_avisos_funcionarios` (`id_funcionario_criador`);

--
-- Índices de tabela `avisos_destinatarios`
--
ALTER TABLE `avisos_destinatarios`
  ADD PRIMARY KEY (`id_destinatario`),
  ADD UNIQUE KEY `uq_aviso_destinatario` (`id_aviso`,`tipo_destinatario`,`id_usuario`),
  ADD KEY `idx_destinatario_usuario` (`tipo_destinatario`,`id_usuario`);

--
-- Índices de tabela `avisos_lidos`
--
ALTER TABLE `avisos_lidos`
  ADD PRIMARY KEY (`id_aviso_lido`),
  ADD KEY `idx_avisos_lidos_aviso` (`id_aviso`),
  ADD KEY `idx_avisos_lidos_funcionario` (`id_funcionario`),
  ADD KEY `idx_avisos_lidos_cliente` (`id_cliente`);

--
-- Índices de tabela `cargos`
--
ALTER TABLE `cargos`
  ADD PRIMARY KEY (`id_cargo`),
  ADD UNIQUE KEY `nome` (`nome`);

--
-- Índices de tabela `chamados_suporte`
--
ALTER TABLE `chamados_suporte`
  ADD PRIMARY KEY (`id_chamado`),
  ADD KEY `idx_chamados_ip_data` (`ip`,`data_criacao`),
  ADD KEY `idx_chamados_status` (`status_envio`);

--
-- Índices de tabela `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`id_cliente`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `cpf` (`cpf`);

--
-- Índices de tabela `consultas`
--
ALTER TABLE `consultas`
  ADD PRIMARY KEY (`id_consulta`),
  ADD KEY `idx_consultas_data_hora` (`data_consulta`,`hora_consulta`),
  ADD KEY `idx_consultas_pet` (`id_pet`),
  ADD KEY `idx_consultas_funcionario` (`id_funcionario`),
  ADD KEY `idx_consultas_cliente_criador` (`id_cliente_criador`),
  ADD KEY `idx_consultas_funcionario_criador` (`id_funcionario_criador`),
  ADD KEY `idx_consultas_status` (`status`);

--
-- Índices de tabela `exames`
--
ALTER TABLE `exames`
  ADD PRIMARY KEY (`id_exame`),
  ADD KEY `idx_exames_pet` (`id_pet`),
  ADD KEY `idx_exames_consulta` (`id_consulta`),
  ADD KEY `idx_exames_status` (`status`),
  ADD KEY `fk_exames_funcionarios` (`id_funcionario`);

--
-- Índices de tabela `funcionarios`
--
ALTER TABLE `funcionarios`
  ADD PRIMARY KEY (`id_funcionario`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `cpf` (`cpf`),
  ADD KEY `idx_funcionarios_cargo` (`id_cargo`),
  ADD KEY `idx_funcionarios_ativo` (`ativo`);

--
-- Índices de tabela `horarios_funcionarios`
--
ALTER TABLE `horarios_funcionarios`
  ADD PRIMARY KEY (`id_horario`),
  ADD KEY `idx_horarios_funcionario` (`id_funcionario`),
  ADD KEY `idx_horarios_dia` (`dia_semana`,`ativo`);

--
-- Índices de tabela `pets`
--
ALTER TABLE `pets`
  ADD PRIMARY KEY (`id_pet`),
  ADD KEY `idx_pets_cliente` (`id_cliente`),
  ADD KEY `idx_pets_nome` (`nome`),
  ADD KEY `fk_pets_tutor_secundario` (`id_tutor_secundario`);

--
-- Índices de tabela `prontuarios`
--
ALTER TABLE `prontuarios`
  ADD PRIMARY KEY (`id_prontuario`),
  ADD KEY `idx_prontuarios_pet` (`id_pet`),
  ADD KEY `idx_prontuarios_consulta` (`id_consulta`),
  ADD KEY `idx_prontuarios_funcionario` (`id_funcionario`);

--
-- Índices de tabela `protocolos_vacinas`
--
ALTER TABLE `protocolos_vacinas`
  ADD PRIMARY KEY (`id_protocolo`);

--
-- Índices de tabela `tokens_recuperacao`
--
ALTER TABLE `tokens_recuperacao`
  ADD PRIMARY KEY (`id_token`),
  ADD UNIQUE KEY `token_hash` (`token_hash`),
  ADD KEY `idx_tokens_cliente` (`id_cliente`),
  ADD KEY `idx_tokens_funcionario` (`id_funcionario`),
  ADD KEY `idx_tokens_expiracao` (`expira_em`);

--
-- Índices de tabela `vacinas`
--
ALTER TABLE `vacinas`
  ADD PRIMARY KEY (`id_vacina`),
  ADD KEY `idx_vacinas_pet` (`id_pet`),
  ADD KEY `idx_vacinas_consulta` (`id_consulta`),
  ADD KEY `idx_vacinas_data` (`data_aplicacao`),
  ADD KEY `fk_vacinas_funcionarios` (`id_funcionario`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `avisos`
--
ALTER TABLE `avisos`
  MODIFY `id_aviso` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `avisos_destinatarios`
--
ALTER TABLE `avisos_destinatarios`
  MODIFY `id_destinatario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de tabela `avisos_lidos`
--
ALTER TABLE `avisos_lidos`
  MODIFY `id_aviso_lido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT de tabela `cargos`
--
ALTER TABLE `cargos`
  MODIFY `id_cargo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT de tabela `chamados_suporte`
--
ALTER TABLE `chamados_suporte`
  MODIFY `id_chamado` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id_cliente` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT de tabela `consultas`
--
ALTER TABLE `consultas`
  MODIFY `id_consulta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1436;

--
-- AUTO_INCREMENT de tabela `exames`
--
ALTER TABLE `exames`
  MODIFY `id_exame` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=412;

--
-- AUTO_INCREMENT de tabela `funcionarios`
--
ALTER TABLE `funcionarios`
  MODIFY `id_funcionario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de tabela `horarios_funcionarios`
--
ALTER TABLE `horarios_funcionarios`
  MODIFY `id_horario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT de tabela `pets`
--
ALTER TABLE `pets`
  MODIFY `id_pet` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=67;

--
-- AUTO_INCREMENT de tabela `prontuarios`
--
ALTER TABLE `prontuarios`
  MODIFY `id_prontuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=711;

--
-- AUTO_INCREMENT de tabela `protocolos_vacinas`
--
ALTER TABLE `protocolos_vacinas`
  MODIFY `id_protocolo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `tokens_recuperacao`
--
ALTER TABLE `tokens_recuperacao`
  MODIFY `id_token` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT de tabela `vacinas`
--
ALTER TABLE `vacinas`
  MODIFY `id_vacina` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=46;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `avisos`
--
ALTER TABLE `avisos`
  ADD CONSTRAINT `fk_avisos_funcionarios` FOREIGN KEY (`id_funcionario_criador`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Restrições para tabelas `avisos_destinatarios`
--
ALTER TABLE `avisos_destinatarios`
  ADD CONSTRAINT `fk_aviso_destinatario_aviso` FOREIGN KEY (`id_aviso`) REFERENCES `avisos` (`id_aviso`) ON DELETE CASCADE;

--
-- Restrições para tabelas `avisos_lidos`
--
ALTER TABLE `avisos_lidos`
  ADD CONSTRAINT `fk_avisos_lidos_avisos` FOREIGN KEY (`id_aviso`) REFERENCES `avisos` (`id_aviso`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_avisos_lidos_clientes` FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_avisos_lidos_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Restrições para tabelas `consultas`
--
ALTER TABLE `consultas`
  ADD CONSTRAINT `fk_consultas_cliente_criador` FOREIGN KEY (`id_cliente_criador`) REFERENCES `clientes` (`id_cliente`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_consultas_funcionario_criador` FOREIGN KEY (`id_funcionario_criador`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_consultas_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_consultas_pets` FOREIGN KEY (`id_pet`) REFERENCES `pets` (`id_pet`) ON UPDATE CASCADE;

--
-- Restrições para tabelas `exames`
--
ALTER TABLE `exames`
  ADD CONSTRAINT `fk_exames_consultas` FOREIGN KEY (`id_consulta`) REFERENCES `consultas` (`id_consulta`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_exames_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_exames_pets` FOREIGN KEY (`id_pet`) REFERENCES `pets` (`id_pet`) ON UPDATE CASCADE;

--
-- Restrições para tabelas `funcionarios`
--
ALTER TABLE `funcionarios`
  ADD CONSTRAINT `fk_funcionarios_cargos` FOREIGN KEY (`id_cargo`) REFERENCES `cargos` (`id_cargo`) ON UPDATE CASCADE;

--
-- Restrições para tabelas `horarios_funcionarios`
--
ALTER TABLE `horarios_funcionarios`
  ADD CONSTRAINT `fk_horarios_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Restrições para tabelas `pets`
--
ALTER TABLE `pets`
  ADD CONSTRAINT `fk_pets_clientes` FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pets_tutor_secundario` FOREIGN KEY (`id_tutor_secundario`) REFERENCES `clientes` (`id_cliente`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Restrições para tabelas `prontuarios`
--
ALTER TABLE `prontuarios`
  ADD CONSTRAINT `fk_prontuarios_consultas` FOREIGN KEY (`id_consulta`) REFERENCES `consultas` (`id_consulta`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_prontuarios_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_prontuarios_pets` FOREIGN KEY (`id_pet`) REFERENCES `pets` (`id_pet`) ON UPDATE CASCADE;

--
-- Restrições para tabelas `tokens_recuperacao`
--
ALTER TABLE `tokens_recuperacao`
  ADD CONSTRAINT `fk_tokens_clientes` FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_tokens_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Restrições para tabelas `vacinas`
--
ALTER TABLE `vacinas`
  ADD CONSTRAINT `fk_vacinas_consultas` FOREIGN KEY (`id_consulta`) REFERENCES `consultas` (`id_consulta`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_vacinas_funcionarios` FOREIGN KEY (`id_funcionario`) REFERENCES `funcionarios` (`id_funcionario`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_vacinas_pets` FOREIGN KEY (`id_pet`) REFERENCES `pets` (`id_pet`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
