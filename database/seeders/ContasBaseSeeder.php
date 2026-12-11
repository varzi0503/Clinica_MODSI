<?php

namespace Database\Seeders;

use App\Models\Perfil;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

/**
 * Só os perfis fixos e as duas contas iniciais (administrador e rececionista), sem dados de
 * demonstração. É o ponto de partida do roteiro de teste do README (secção 9), que cria à mão
 * as especialidades, os profissionais e os pacientes de que precisa:
 *
 *     php artisan migrate:fresh --seed --seeder=ContasBaseSeeder
 */
class ContasBaseSeeder extends Seeder
{
    use WithoutModelEvents;

    public function run(): void
    {
        // Os perfis fixos da aplicação: o acesso está ligado ao nome (sem tabela de permissões).
        $perfis = collect(Perfil::NOMES)
            ->mapWithKeys(fn (string $nome) => [$nome => Perfil::firstOrCreate(['nome' => $nome])]);

        User::factory()->create([
            'perfil_id' => $perfis['administrador']->id,
            'name' => 'Administrador',
            'email' => 'admin@example.com',
        ]);

        User::factory()->create([
            'perfil_id' => $perfis['rececionista']->id,
            'name' => 'Test User',
            'email' => 'test@example.com',
        ]);
    }
}
