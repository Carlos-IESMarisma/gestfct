<?php
namespace App\Controllers;

use App\Core\Controller;

class InicioController extends Controller
{
    public function index(): void
    {
        $this->vista('inicio', ['titulo' => 'GestFCT']);
    }
}
