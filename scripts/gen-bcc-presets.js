const fs = require('fs');
const path = require('path');

const ANCHOR_IN = '914456685542400';
const ANCHOR_OUT = '914710955558400';

function presetXml(baseId, cnName, matchName) {
  // baseId..baseId+3: FilterPresetItem, FilterPreset, VideoFilterComponent, TreeItem
  const id = baseId;
  return `	<FilterPresetItem ObjectID="${id}" ClassID="e56c9ba0-91cb-4f21-9174-c1b52448c6c9" Version="1">
		<EffectItem Version="1">
			<EffectFlavor>5</EffectFlavor>
			<EffectIsShorcut>false</EffectIsShorcut>
		</EffectItem>
		<FilterPreset ObjectRef="${id + 1}"/>
	</FilterPresetItem>
	<FilterPreset ObjectID="${id + 1}" ClassID="ee52a7d2-069e-47f7-aa30-e3e3286b65a3" Version="2">
		<Node Version="1">
		</Node>
		<Type>0</Type>
		<Speed>1.000000000000000000000000</Speed>
		<Component ObjectRef="${id + 2}"/>
		<MediaType>228cda18-3625-4d2d-951e-348879e4ed93</MediaType>
		<FilterMatchName>${matchName}</FilterMatchName>
		<AnchorOutPoint>${ANCHOR_OUT}</AnchorOutPoint>
		<Description>${cnName}（默认参数）</Description>
		<AnchorInPoint>${ANCHOR_IN}</AnchorInPoint>
	</FilterPreset>
	<VideoFilterComponent ObjectID="${id + 2}" ClassID="d10da199-beea-4dd1-b941-ed3a78766d50" Version="7">
		<Component Version="3">
			<ID>0</ID>
			<Node Version="1">
				<Children Version="1">
				</Children>
				<Properties Version="1">
					<ECP.Filter.Expanded>true</ECP.Filter.Expanded>
				</Properties>
			</Node>
			<Bypass>false</Bypass>
			<Params Version="1">
			</Params>
			<Intrinsic>false</Intrinsic>
			<DisplayName>${cnName}</DisplayName>
		</Component>
		<MatchName>${matchName}</MatchName>
		<SequenceID>1</SequenceID>
		<VideoFilterType>2</VideoFilterType>
	</VideoFilterComponent>
	<TreeItem ObjectID="${id + 3}" ClassID="025f59ac-1f29-42c0-9897-ada1059bd547" Version="3">
		<TreeItemBase Version="4">
			<Data ObjectRef="${id}"/>
			<Name>${cnName}</Name>
			<Node Version="1">
			</Node>
			<Locked>false</Locked>
		</TreeItemBase>
	</TreeItem>`;
}

function buildFile(presets) {
  const items = presets.map((p, i) => `			<Item Index="${i}" ObjectRef="${5 + i * 4 + 3}"/>`).join('\n');
  const blocks = presets.map((p, i) => presetXml(5 + i * 4, p.cn, p.match));
  return `<?xml version="1.0" encoding="UTF-8"?>
<PremiereData Version="3">
	<Tree ObjectRef="1"/>
	<Tree ObjectID="1" ClassID="177f2841-dd5b-43bd-9d9a-79e231bd47dd" Version="1">
		<Node Version="1">
		</Node>
		<RootBin ObjectRef="2"/>
	</Tree>
	<BinTreeItem ObjectID="2" ClassID="5e0f46fa-384f-4c09-bc53-0b8e2b7005b5" Version="4">
		<Items Version="1">
			<Item Index="0" ObjectRef="3"/>
		</Items>
		<Expanded>false</Expanded>
		<Sorted>false</Sorted>
		<TreeItemBase Version="4">
			<Node Version="1">
			</Node>
			<Name>Root</Name>
			<Locked>false</Locked>
		</TreeItemBase>
	</BinTreeItem>
	<BinTreeItem ObjectID="3" ClassID="5e0f46fa-384f-4c09-bc53-0b8e2b7005b5" Version="4">
		<Items Version="1">
${items}
		</Items>
		<Expanded>true</Expanded>
		<Sorted>true</Sorted>
		<TreeItemBase Version="4">
			<Node Version="1">
				<Properties Version="1">
					<HandlerEffects.EffectItemTree.PresetsBin>1</HandlerEffects.EffectItemTree.PresetsBin>
				</Properties>
			</Node>
			<Name>预设</Name>
			<Data ObjectRef="4"/>
			<Locked>false</Locked>
		</TreeItemBase>
	</BinTreeItem>
	<EffectBinItem ObjectID="4" ClassID="5f513d71-0018-4405-a10b-bf5597f99960" Version="1">
		<Flavor>1</Flavor>
	</EffectBinItem>
${blocks.join('\n')}
</PremiereData>
`;
}

const mode = process.argv[2] || 'test';
let presets, out;
if (mode === 'test') {
  presets = [
    { cn: 'BCC-美颜', match: 'AE.BCC Beauty Studio' },
    { cn: 'BCC-四角定位', match: 'AE.BCC Corner Pin Studio' },
    { cn: 'BCC-投影', match: 'AE.BCC Cast Shadow' },
  ];
  out = path.join(__dirname, '..', 'dist', 'BCC-test.prfpset');
} else {
  presets = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
  out = process.argv[4];
}
fs.writeFileSync(out, buildFile(presets), { encoding: 'utf8' });
console.log('written:', out, 'presets:', presets.length);
