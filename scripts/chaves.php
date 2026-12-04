<?php
// Faz sistema.chave_acesso (SIP) bater com as chaves do .env, seja qual for a origem do dump.
// Formato da chave: crc (8 caracteres) + segredo. O banco guarda bcrypt(md5(segredo)).
$con = pg_connect(sprintf(
    'host=%s port=%s dbname=%s user=%s password=%s',
    getenv('DATABASE_HOST'), getenv('DATABASE_PORT'), getenv('SIP_DATABASE_NAME'),
    getenv('SIP_DATABASE_USER'), getenv('SIP_DATABASE_PASSWORD')
));
if (!$con) {
    exit(1);
}
foreach (['SEI', 'SIP'] as $sigla) {
    $chave = getenv($sigla . '_CHAVE_ACESSO');
    $hash = password_hash(md5(substr($chave, 8)), PASSWORD_BCRYPT, ['cost' => 12]);
    $hash = '$2a$' . substr($hash, 4);
    $ok = pg_query_params($con, 'update sistema set crc=$1, chave_acesso=$2 where sigla=$3',
        [substr($chave, 0, 8), $hash, $sigla]);
    if (!$ok || pg_affected_rows($ok) !== 1) {
        fwrite(STDERR, "Falha ao gravar a chave de acesso do $sigla\n");
        exit(1);
    }
}
