<?php

session_start();

// Apaga todos os dados da sessão atual.
$_SESSION = [];

// Remove o cookie da sessão.
if (ini_get("session.use_cookies")) {
    $parametros = session_get_cookie_params();

    setcookie(
        session_name(),
        "",
        time() - 42000,
        $parametros["path"],
        $parametros["domain"],
        $parametros["secure"],
        $parametros["httponly"]
    );
}

// Encerra a sessão.
session_destroy();

// Redireciona para a página inicial correta.
header("Location: /Projeto_Petcare/html/home.html");
exit;

?>
