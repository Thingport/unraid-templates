<?php
// Prints the "docker create" command Unraid makes of a template, using Unraid's own code (Helpers.php in
// github.com/unraid/webgui), and makes the template's folders as Unraid does.
// Usage: php -d short_open_tag=1 unraid-command.php <Helpers.php> <template.xml> <docroot>
[, $helpers, $template, $docroot] = $argv;

// What Unraid fills in from the server's settings.
$var = ['timeZone' => 'Europe/London', 'NAME' => 'Tower'];
$subnet = ['bridge' => '', 'host' => '', 'none' => ''];
$driver = ['bridge' => 'bridge', 'host' => 'host', 'none' => 'null'];

ob_start(); // Helpers.php has blank lines outside its PHP tags.
require $helpers;
ob_end_clean();

[$command] = xmlToCommand($template, true);
echo $command, "\n";
