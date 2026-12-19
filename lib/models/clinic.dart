/// 프로토타입에서만 사용하는 Figma 예시 데이터.
typedef Department = ({String name, String icon});

/// icon에는 assets/icons의 확장자를 뺀 파일명을 넣는다.
/// 홈 소아과와 신청 소아과는 원본의 이미지 크롭이 달라 별도로 관리한다.
const departments = [
  (name: '내과', icon: 'internal'),
  (name: '이빈후과', icon: 'ent'),
  (name: '피부과', icon: 'skin'),
  (name: '가정의학과', icon: 'family'),
  (name: '정신건강의학과', icon: 'mental'),
  (name: '소아과', icon: 'child_consult'),
  (name: '비뇨의학과', icon: 'urology'),
  (name: '산부인과', icon: 'ob'),
];
const categories = [
  (name: '감기/독감', icon: 'cold'),
  (name: '피부과', icon: 'skin'),
  (name: '소화불량', icon: 'indigestion'),
  (name: '소아과', icon: 'child'),
  (name: '안과', icon: 'eye'),
  (name: '이빈후과', icon: 'ent'),
  (name: '방광염', icon: 'bladder'),
  (name: '전체보기', icon: 'all'),
];

/// 홈에서 증상명을 눌러도 확인 화면에는 진료과 이름과 과목 아이콘을 표시한다.
/// 신청 목록에 없는 안과는 홈 아이콘을 그대로 사용한다.
Department? departmentForCategory(String name) => switch (name) {
  '감기/독감' || '소화불량' => departments.firstWhere((d) => d.name == '내과'),
  '방광염' => (name: '비뇨기과', icon: 'urology'),
  '안과' => categories.firstWhere((d) => d.name == name),
  _ => departments.where((d) => d.name == name).firstOrNull,
};

const hospitals = [('행복 내과의원', '흑석동'), ('연세 봄 내과', '흑석동'), ('하늘 가람 내과', '상도동')];
// 목록과 상세, 처방전은 필터 전의 동일한 인덱스를 사용한다.
const doctors = [
  ('김성윤 의사', '닥터킴이비인후과', '10분 내 진료 가능'),
  ('한진수 의사', '서여의도의원', '20분 내 진료 가능'),
  ('성지영', '민이비인후과의원', '10분 내 진료 가능'),
  ('이민호 의사', '퀴앤코플러스이비인후과의원', '10분 내 진료 가능'),
  ('오상연 의사', '오상연내과의원', ''),
  ('이연수 의사', '세명내과의원', '20분 내 진료 가능'),
  ('민소희 의사', '중앙내과의원', '20분 내 진료 가능'),
  ('한수연 의사', '중앙대학교병원', '10분 내 진료 가능'),
];
const recommendedDoctor = 6;
const dongjakDoctors = [3, 4, 5, 6, 7];
const specialties = [
  '이빈후과전문의',
  '가정의학과전문의',
  '이빈후과전문의',
  '이빈후과전문의',
  '내과전문의',
  '이빈후과전문의',
  '내과전문의',
  '종합병원',
];
const pharmacies = [
  ('바름약국', '서울특별시 동작구 흑석로 101', '50m'),
  ('씨에이정문약국,공공심야약국', '서울특별시 동작구 흑석로 108', '80m'),
  ('명수대약국', '서울특별시 동작구 서달로 151', '120m'),
  ('정다운메디칼우리약국', '서울특별시 동작구 흑석로 101-1', '150m'),
  ('천사약국', '서울특별시 동작구 흑석로 105 1층 천사약국', '230m'),
];

/// Figma 원본 순서대로 1부터 번호를 붙인다. 필터링 전 인덱스를 사용한다.
/// 별도 335px 상세 레이어가 없는 곳은 해당 행의 사진을 그대로 표시한다.
String providerPhoto(int index, {required bool pharmacy, bool detail = false}) {
  final name = pharmacy ? 'ph${index + 1}' : 'doc${index + 1}';
  const largePhotos = {'doc4', 'ph1'};
  return detail && largePhotos.contains(name) ? '${name}_detail' : name;
}
