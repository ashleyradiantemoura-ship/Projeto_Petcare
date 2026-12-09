<?php
/** Resolve exclusivamente o valor salvo em pets.foto. */
function caminhoFotoPet($foto): string
{
    $padrao = '../imagens/icon_patanull.png';
    $foto = trim((string) $foto);
    if ($foto === '') {
        return $padrao;
    }

    $foto = str_replace('\\', '/', $foto);
    $foto = preg_replace('~^(?:\./|\.\./)+~', '', $foto);
    $foto = preg_replace('~^imagens/~i', '', $foto);
    if (str_contains($foto, '..') || str_starts_with($foto, '/') || preg_match('~^[a-z]+:~i', $foto)) {
        return $padrao;
    }

    // Aceita nome do arquivo, pets/arquivo.ext ou imagens/pets/arquivo.ext.
    if (!preg_match('~^(?:pets/)?[a-zA-Z0-9_.-]+\.(?:png|jpg|jpeg|webp|gif)$~i', $foto)) {
        return $padrao;
    }

    $raiz = realpath(__DIR__ . '/../imagens');
    if ($raiz === false) {
        return $padrao;
    }
    $caminho = realpath($raiz . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $foto));
    if ($caminho === false || !is_file($caminho) || !str_starts_with($caminho, $raiz . DIRECTORY_SEPARATOR)) {
        return $padrao;
    }

    return '../imagens/' . implode('/', array_map('rawurlencode', explode('/', $foto)));
}
