<?php
/**
 * Funções comuns às rotas JSON (recuperação de senha e suporte).
 * Tudo protegido por function_exists para não conflitar com helpers já existentes.
 */

if (!function_exists('responderJson')) {
    function responderJson(array $dados, int $statusHttp = 200): never
    {
        http_response_code($statusHttp);

        echo json_encode($dados, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

        exit;
    }
}

if (!function_exists('petcareLength')) {
    function petcareLength(string $texto): int
    {
        return function_exists('mb_strlen') ? mb_strlen($texto, 'UTF-8') : strlen($texto);
    }
}

if (!function_exists('textoSeguro')) {
    function textoSeguro(string $texto): string
    {
        return htmlspecialchars($texto, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    }
}

if (!function_exists('petcareIpCliente')) {
    function petcareIpCliente(): string
    {
        return substr((string) ($_SERVER['REMOTE_ADDR'] ?? 'desconhecido'), 0, 45);
    }
}
