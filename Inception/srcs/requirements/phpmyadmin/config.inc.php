<?php

$blowfishSecret = getenv('PMA_BLOWFISH_SECRET');
if ($blowfishSecret === false || strlen($blowfishSecret) < 32) {
	die('PMA_BLOWFISH_SECRET must be set and contain at least 32 characters.');
}

$cfg['blowfish_secret'] = $blowfishSecret;

$i = 0;
$i++;

$cfg['Servers'][$i]['auth_type'] = 'cookie';
$cfg['Servers'][$i]['host'] = getenv('PMA_HOST') ?: 'mariadb';
$cfg['Servers'][$i]['port'] = getenv('PMA_PORT') ?: '3306';
$cfg['Servers'][$i]['compress'] = false;
$cfg['Servers'][$i]['AllowNoPassword'] = false;

$cfg['UploadDir'] = '';
$cfg['SaveDir'] = '';
