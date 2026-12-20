# Recursos e procedência

| Recurso | Origem observada | Situação e verificação necessária |
|---|---|---|
| models/truck.glb | [Registro local](../models/LEIA-ME.txt) identifica Tripo Studio e exportação. Malha descomprimida para uso na Godot. | Não localizar comprovante no Git não significa licença inválida. Obter termos aplicáveis àquela exportação e prova de direitos antes de distribuir. |
| models/truck_truck_basecolor.jpg | Textura presente junto ao modelo | Confirmar vínculo, autoria e condições de redistribuição separadamente. |
| Kit, Building3D, ArmyUnit3D, ambiente, mapa e efeitos | Geometria gerada pelos scripts e shaders embutidos em Environment3D, MapPropsGenerator e ProvinceTerrain3D | Registrar autoria e eventuais fontes externas. Não presumir licença de terceiros. |
| Imagens do dossiê e raiz | Capturas do projeto | Manter contexto, verificar direitos dos elementos visíveis antes de uso promocional. |
| Áudio | Nenhum fluxo integrado identificado | Para novos sons registrar fonte, autor, licença e atribuição antes de incorporar. |

**Importação atual.** O arquivo de importação do GLB habilita geração de LOD e malhas de sombra. [Convoy](../visual/Convoy.gd) tenta recurso de cena ou GLTFDocument, escala o veículo e oferece construção procedural. Preview confirmou o modelo importado. O caminho alternativo sem GLB não foi testado. O backup citado em models/LEIA-ME.txt é ignorado pelo Git e não acompanha um clone.

**Protocolo proposto.** Registrar fonte, data, titular, escopo de uso, atribuição e evidência privada quando houver dados pessoais. Versionar fonte necessária e parâmetros de importação. Preservar originais em local apropriado, com acesso controlado. Não incluir instaladores, cache ou arquivos grandes de trabalho. Medir escala, orientação, materiais, textura, triângulos, memória e custo no alvo antes de reduzir qualidade. Verificar exportação limpa e inventário de licenças antes da distribuição.
