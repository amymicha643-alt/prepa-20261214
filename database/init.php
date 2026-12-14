<?php
$f = __DIR__ . '/moto.db';
if (file_exists($f)) unlink($f);
$db = new PDO("sqlite:$f", null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$db->exec(file_get_contents(__DIR__ . '/schema.sql'));
$db->exec(file_get_contents(__DIR__ . '/data.sql'));
echo "Base créée.\n";
