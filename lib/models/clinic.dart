/// 프로토타입에서만 사용하는 Figma 예시 데이터.
typedef Department = ({String name, String icon});

/// 기본 선택은 첫 항목이다. icon에는 assets/icons의 확장자를 뺀 파일명을 넣는다.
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
  (name: '내과', icon: 'internal'),
  (name: '소아과', icon: 'child'),
  (name: '안과', icon: 'eye'),
  (name: '이빈후과', icon: 'ent'),
  (name: '방광염', icon: 'bladder'),
  (name: '전체보기', icon: 'all'),
];

/// 홈에서 증상명을 눌러도 확인 화면에는 진료과 이름과 과목 아이콘을 표시한다.
/// 신청 목록에 없는 안과는 홈 아이콘을 그대로 사용한다.
Department? departmentForCategory(String name) => switch (name) {
  '감기/독감' => departments.firstWhere((d) => d.name == '내과'),
  '방광염' => (name: '비뇨기과', icon: 'urology'),
  '안과' => categories.firstWhere((d) => d.name == name),
  _ => departments.where((d) => d.name == name).firstOrNull,
};

const hospitals = [('행복 내과의원', '흑석동'), ('연세 봄 내과', '흑석동'), ('하늘 가람 내과', '상도동')];
const doctors = [
  ('이민호 의사', '흑석의원', '10분 내 진료 가능'),
  ('강정민 의사', '한마음내과', ''),
  ('이연수 의사', '중앙대내과', '20분 내 진료 가능'),
  ('민소희 의사', '튼튼의원', '30분 내 진료 가능'),
  ('한수연 의사', '상도내과', '10분 내 진료 가능'),
];
const pharmacies = [
  ('중앙메디컬약국', '동작구 흑석로 84', '50m'),
  ('건강온누리약국', '동작구 흑석로 88', '80m'),
  ('우리동네약국', '동작구 흑석로 92', '120m'),
  ('늘봄약국', '동작구 흑석로 76', '150m'),
  ('서울메디약국', '동작구 흑석로 68', '230m'),
];

const specialties = ['이빈후과전문의', '내과전문의', '이빈후과전문의', '', '내과전문의'];
