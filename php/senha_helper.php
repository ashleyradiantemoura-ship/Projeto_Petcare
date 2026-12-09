<?php
/**
 * Função no processamento de login para aceitar senhas novas (hash)
 * e, temporariamente, contas antigas que ainda tenham senha em texto simples.
 * Migre a senha antiga para hash depois da primeira autenticação bem-sucedida.
 */
function petcareVerificarSenha(string $senhaDigitada, string $senhaArmazenada): bool
{
    $pareceHash = preg_match('/^\$(2[ayb]|argon2i|argon2id)\$/', $senhaArmazenada) === 1;

    if ($pareceHash) {
        return password_verify($senhaDigitada, $senhaArmazenada);
    }

    // Compatibilidade temporária com contas antigas; o cadastro novo deve usar hash.
    return hash_equals($senhaArmazenada, $senhaDigitada);
}
