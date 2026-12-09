<?php
/**
 * Configuração única de e-mail da PetCare (SMTP).
 *
 * Cada valor pode ser sobrescrito por variável de ambiente (recomendado em
 * produção). Se a variável não existir, vale o padrão abaixo.
 *
 *  Variável de ambiente        Padrão
 *  PETCARE_SMTP_HOST           smtp.gmail.com
 *  PETCARE_SMTP_PORT           587
 *  PETCARE_SMTP_ENCRYPTION     tls   (tls = STARTTLS/587 | ssl = SSL direto/465 | none = sem TLS, só testes locais)
 *  PETCARE_SMTP_USERNAME       conta SMTP
 *  PETCARE_SMTP_PASSWORD       senha de aplicativo (para Gmail, 16 caracteres)
 *  PETCARE_SMTP_FROM_EMAIL     remetente (no Gmail, o mesmo da conta)
 *  PETCARE_SMTP_FROM_NAME      PetCare Clínica
 *  PETCARE_SUPORTE_EMAIL       e-mail que recebe os chamados do suporte
 */

if (!function_exists('petcare_env')) {
    function petcare_env(string $nome, string $padrao): string
    {
        $valor = getenv($nome);

        return ($valor !== false && trim($valor) !== '') ? trim($valor) : $padrao;
    }
}


defined('SMTP_HOST')       || define('SMTP_HOST', petcare_env('PETCARE_SMTP_HOST', 'smtp.gmail.com'));
defined('SMTP_PORT')       || define('SMTP_PORT', (int) petcare_env('PETCARE_SMTP_PORT', '587'));
defined('SMTP_ENCRYPTION') || define('SMTP_ENCRYPTION', strtolower(petcare_env('PETCARE_SMTP_ENCRYPTION', 'tls')));
defined('SMTP_USERNAME')   || define('SMTP_USERNAME', petcare_env('PETCARE_SMTP_USERNAME', 'petcare.clinica18@gmail.com'));
// Espaços da senha de aplicativo do Google são removidos automaticamente pelo smtp.php.
defined('SMTP_PASSWORD')   || define('SMTP_PASSWORD', petcare_env('PETCARE_SMTP_PASSWORD', 'btly gqkw nyth rhgc'));
defined('SMTP_FROM_EMAIL') || define('SMTP_FROM_EMAIL', petcare_env('PETCARE_SMTP_FROM_EMAIL', 'petcare.clinica18@gmail.com'));
defined('SMTP_FROM_NAME')  || define('SMTP_FROM_NAME', petcare_env('PETCARE_SMTP_FROM_NAME', 'PetCare Clínica'));

// Destino dos chamados enviados pela tela de Suporte (mesmo valor que já era usado).
defined('SUPORTE_EMAIL')   || define('SUPORTE_EMAIL', petcare_env('PETCARE_SUPORTE_EMAIL', 'petcare.clinica18@gmail.com'));