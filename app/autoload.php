<?php

use Doctrine\Common\Annotations\AnnotationRegistry;
use Composer\Autoload\ClassLoader;

/** @var ClassLoader $loader */
$loader = require __DIR__.'/../vendor/autoload.php';

AnnotationRegistry::registerLoader([$loader, 'loadClass']);

// Symfony 3.4 Intl + ICU >= 64 (в контейнере ICU 76): locale_parse('root') теперь возвращает [],
// поэтому Locale::getFallback() зацикливается ('en' -> 'root' -> false -> 'en_US' -> 'en' -> ...),
// а BundleEntryReader копит $testedLocales, пока не съест memory_limit целиком
// (Allowed memory size exhausted в BundleEntryReader.php:134 — вешало страницы админки).
// Отключаем цепочку fallback: данные локали в symfony/intl полные и читаются напрямую.
\Symfony\Component\Intl\Locale::setDefaultFallback(null);

return $loader;
