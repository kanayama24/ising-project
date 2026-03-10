#!/usr/bin/env julia

using Test
include("../src/MCIsing2D.jl")
using .MCIsing2D

@testset "energy L=2 all spins up" begin
    # 2x2 すべて +1 の配置
    spins = [1 1;
             1 1]
    # 逆温度 beta はここでは任意でよいので 0.5，J=1.0 とする
    sys = IsingSystem(spins, 2, 0.5, 1.0)

    # 2x2 全スピン +1 のとき，この energy 実装では E = -8.0 となる
    @test energy(sys) == -8.0
end
