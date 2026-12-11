<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Perfis fixos e contas iniciais; depois, os dados de demonstração
        // (especialidades, profissionais, horários, pacientes e consultas).
        $this->call(ContasBaseSeeder::class);
        $this->call(DemoSeeder::class);
    }
}
