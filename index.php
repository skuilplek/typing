<?php

//https://www.codingnepalweb.com/typing-speed-test-game-html-javascript/

//TODO Make keyboard image a popup image when clicking on a button

if (isset($_GET['data'])) {
    $filename = $_GET['data'];
    $filename = urldecode(base64_decode($filename));
    if ($filename == 'get_keyboard_chars') {
        $data = '"' . get_keyboard_chars() . '"';
    } else {
        $data = file($filename);
        foreach ($data as $x => $v) {
            if (empty($v)) {
                unset($data[$x]);
                continue;
            }
            $v = trim($v);
            $v = str_replace('"', '\"', $v);
            $data[$x] = $v;
        }
        $data = '"' . implode('",' . "\n" . '"', $data) . '"';
    }

    $template = file_get_contents('theme/typing.tpl');
    $values = [
        'MAXTIME' => 120,
        'CCTIME' => time(),
        'DATA' => $data,
        'HEADING' => name($filename),
    ];
    $template = str_replace(array_keys($values), $values, $template);
    echo $template;
    exit;
} else {
    $data_list = [];
    $btn = [
        'name' => 'Random Characters',
        'href' => '/index.php?data=' . urlencode(base64_encode('get_keyboard_chars')),
        'file' => 'get_keyboard_chars',
    ];
    $data_list[] = button($btn);
    $data_files = glob('data/*.txt');
    foreach ($data_files as $file) {
        $btn = [
            'name' => name($file),
            'href' => '/index.php?data=' . urlencode(base64_encode($file)),
            'file' => $file,
        ];
        $data_list[] = button($btn);
    }

    $template = file_get_contents('theme/index.tpl');
    $values = [
        'HEADING' => 'Select a practice file',
        'DATA' => implode(' ', $data_list),
    ];
    $template = str_replace(array_keys($values), $values, $template);
    echo $template;
    exit;



}

function name($file) {
    $name = basename($file);
    $name = str_replace(['_', '.txt'], [' ', ''], $name);
    $name = ucwords($name);
    return $name;
}

function button($link) {
    $html = '<a class="button" style="padding:7px;" href="' . $link['href'] . '">' . $link['name'] . '</a>';
    return $html;
}

function generateCombinations($characters, $length) {
    foreach (generateCombinationsHelper($characters, $length, '') as $combination) {
        yield $combination;
    }
}

function generateCombinationsHelper($characters, $length, $current) {
    if ($length == 0) {
        yield $current;
        return;
    }

    $lastChar = $current[strlen($current) - 1] ?? null;

    foreach ($characters as $char) {
        if ($char != $lastChar) {
            yield from generateCombinationsHelper($characters, $length - 1, $current . $char);
        }
    }
}

function get_keyboard_chars($words = 50) {
    // Define the characters on the US keyboard
    $charset = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890`~!@#$%^&*()-_=+[{]}\|;:\'",<.>/? ';
    $charset = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890';
    $charset = str_shuffle($charset);

    // Define the length of each combination
    $combination_length = 6;

    // Generate combinations
    $combinations = generateCombinations(str_split($charset), $combination_length);

    // Print the combinations
    $counter = 0;
    $lines = 0;
    $html = '';
    foreach ($combinations as $combo) {
        $combo = str_shuffle($combo);
        $html .= $combo . ' ';
        $counter++;
        if ($counter > $words) {
            $html .= ' ';
            $counter = 0;
            $lines++;
        }
        if ($lines > 0)
            break;
    }
    return $html;
}