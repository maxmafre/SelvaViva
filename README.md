# SelvaViva
Jogo animal Roblox. V6 base do Nexo em src/server/init.server.luau, V7 lobby/economia em src/server/V7.server.luau e src/client/init.client.luau.
Universe 10795999056, place 133817319616607 (Ecos do instinto).
Modelos mesh bonitos ainda em producao.

## V13 meshes Nexo
Asset IDs Model GLB: Lobo 80532898756142, Onca 82880355378204, Coelho 109273522300550, Veado 115878159052506, Capivara 132454964655528, Raposa 130091990227621, Arara 89908877630643. Loader src/server/V13.server.luau carrega via InsertService em ReplicatedStorage/SelvaViva_Meshes e veste jogador/vitrine via SelvaViva_ArtV11.

## V14 mesh sem esferas + pagina do jogo
Correcao: mesh dentro de AnimalV10 > LoboVisual (filtros V6/V10 preservam), limpeza dos procedurais antigos, validacao escala/pivot, NPCs em mesh, fallback procedural visivel. Loader src/server/V14.server.luau, place build/SelvaViva_V14.rbxlx publicado revision 17.
Icone Image asset 92409974250503 e thumbnail Image asset 127960027819431 aplicados via Open Cloud (icon/previews), descricao em assets/descricao.txt aplicada. Arquivos locais assets/ecos-do-instinto-icon.png e assets/ecos-do-instinto-thumbnail.png (binarios nao sobem pelo conector texto).

## V15 floresta em camadas
Referencia do reel do Max: arvores de 6 especies (sumauma, castanheira, acai, figueira, pau-brasil, jovem) com densidade em manchas/clareiras, chao com folha seca/pedra com musgo/galho, sub-bosque de heliconia e taja que se afasta do jogador, cipos balancando, nuvens com volume + Clouds nativo, neblina em camadas (FogStart 170/FogEnd variavel), SunRays e Atmosphere seguindo o ciclo do sol, sombra suave. Tudo ancorado, CastShadow so nas copas, streaming cuida da performance. Loader src/server/V15.server.luau, place build/SelvaViva_V15.rbxlx.
