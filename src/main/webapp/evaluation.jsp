<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8"%>

<%
    // 1. 요청 파라미터 수신
    request.setCharacterEncoding("UTF-8");
    String searchType = request.getParameter("searchType"); // 평가유형 (CLIENT, PM, PEER)
    String keyword = request.getParameter("keyword");       // 검색어 (프로젝트/평가자/피평가자)
    String scoreWork = request.getParameter("scoreWork");   // 업무점수
    String scoreComm = request.getParameter("scoreComm");   // 소통점수

    // null 처리
    if (searchType == null) searchType = "ALL";
    if (keyword == null) keyword = "";
    if (scoreWork == null) scoreWork = "";
    if (scoreComm == null) scoreComm = "";
%>

<html>
<head>
    <title>평가 관리</title>
    <style>
        /* Toss Style CSS 기반 */
        body { margin: 0; padding: 0; background-color: #f2f4f6; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; color: #191f28; }
        .container { max-width: 900px; margin: 40px auto; padding: 0 20px; }
        .card { background: white; border-radius: 24px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; }
        
        /* Filter Styles */
        .filter-section { margin-bottom: 20px; }
        .filter-row { display: flex; gap: 15px; margin-bottom: 15px; flex-wrap: wrap; align-items: center; }
        
        /* Radio Button Style */
        .radio-group { display: flex; gap: 8px; }
        .radio-label {
            cursor: pointer; padding: 10px 18px; border-radius: 20px; border: 1px solid #d1d6db;
            color: #4e5968; font-weight: 600; font-size: 14px; transition: 0.2s; background: white; display: inline-block;
        }
        input[type="radio"] { display: none; }
        input[type="radio"]:checked + .radio-label { background-color: #3182f6; color: white; border-color: #3182f6; }

        /* Inputs */
        input[type="text"], input[type="number"] {
            padding: 12px 16px; border-radius: 12px; border: 1px solid #d1d6db; 
            font-size: 15px; background-color: white; outline: none; width: 200px;
        }
        input[type="number"] { width: 80px; }
        input:focus { border-color: #3182f6; box-shadow: 0 0 0 2px rgba(49, 130, 246, 0.1); }

        /* Button */
        button.action-btn { 
            background: #3182f6; color: white; border: none; padding: 12px 24px; 
            border-radius: 12px; font-weight: bold; cursor: pointer; font-size: 15px;
        }
        button.action-btn:hover { background: #1b64da; }

        /* Employee List Item (Accordion Header) */
        .emp-row { 
            display: flex; justify-content: space-between; align-items: center; 
            padding: 20px 0; border-bottom: 1px solid #f2f4f6; cursor: pointer; 
            transition: background-color 0.2s;
        }
        .emp-row:hover { background-color: #f9fafb; }
        .emp-info { display: flex; align-items: center; gap: 15px; }
        .avatar { 
            width: 48px; height: 48px; background-color: #e8f3ff; border-radius: 50%; 
            display: flex; align-items: center; justify-content: center; 
            font-weight: bold; color: #3182f6; font-size: 18px; 
        }
        .text-group { display: flex; flex-direction: column; }
        .name { font-weight: 700; font-size: 17px; }
        .dept { font-size: 14px; color: #8b95a1; margin-top: 4px; }
        .count-badge {
            background-color: #f2f4f6; color: #4e5968; padding: 6px 12px; 
            border-radius: 16px; font-size: 13px; font-weight: 600;
        }

        /* Detail Table (Accordion Body) */
        .detail-container { display: none; background-color: #f9fafb; padding: 20px; border-radius: 16px; margin-top: 10px; margin-bottom: 20px; }
        .detail-table { width: 100%; border-collapse: collapse; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        .detail-table th { background: #f2f4f6; color: #6b7684; font-weight: 600; padding: 10px; font-size: 13px; text-align: center; }
        .detail-table td { padding: 12px; border-bottom: 1px solid #eee; font-size: 14px; color: #333; text-align: center; vertical-align: middle; }
        .detail-table td.text-left { text-align: left; }
        
        /* Badges for Type */
        .badge { padding: 4px 8px; border-radius: 6px; font-size: 12px; font-weight: bold; }
        .badge-client { background: #ffeea2; color: #5c4b00; }
        .badge-pm { background: #ffd6d9; color: #991b1b; }
        .badge-peer { background: #dcfce7; color: #166534; }

    </style>
    <script>
        function toggleDetail(id) {
            var el = document.getElementById(id);
            if (el.style.display === 'block') {
                el.style.display = 'none';
            } else {
                el.style.display = 'block';
            }
        }
    </script>
</head>
<body>

<div class="container">
    <h2>평가 현황 조회</h2>
    
    <div class="card">
        <form method="get">
            <div class="filter-section">
                <div class="filter-row">
                    <span style="font-weight:600; margin-right:10px;">평가 유형</span>
                    <div class="radio-group">
                        <input type="radio" id="typeAll" name="searchType" value="ALL" <%= searchType.equals("ALL") ? "checked" : "" %>>
                        <label class="radio-label" for="typeAll">전체</label>

                        <input type="radio" id="typeClient" name="searchType" value="CLIENT" <%= searchType.equals("CLIENT") ? "checked" : "" %>>
                        <label class="radio-label" for="typeClient">고객 평가</label>

                        <input type="radio" id="typePM" name="searchType" value="PM" <%= searchType.equals("PM") ? "checked" : "" %>>
                        <label class="radio-label" for="typePM">PM 평가</label>

                        <input type="radio" id="typePeer" name="searchType" value="PEER" <%= searchType.equals("PEER") ? "checked" : "" %>>
                        <label class="radio-label" for="typePeer">동료 평가</label>
                    </div>
                </div>

                <div class="filter-row">
                    <input type="text" name="keyword" placeholder="프로젝트명 / 이름 검색" value="<%= keyword %>" style="flex: 2;">
                    
                    <span style="font-size:14px; font-weight:600; color:#4e5968;">업무</span>
                    <input type="number" name="scoreWork" placeholder="점" min="1" max="5" value="<%= scoreWork %>">
                    
                    <span style="font-size:14px; font-weight:600; color:#4e5968;">소통</span>
                    <input type="number" name="scoreComm" placeholder="점" min="1" max="5" value="<%= scoreComm %>">
                    
                    <button type="submit" class="action-btn" style="flex: 1;">조회하기</button>
                </div>
            </div>
        </form>
    </div>

    <div class="card">
<%
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

        // SQL 생성 (Evaluation + Employee Join + Evaluator Logic)
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT ");
        sql.append("  E_TARGET.EMPLOYEE_ID AS T_ID, ");
        sql.append("  E_TARGET.NAME AS T_NAME, ");
        sql.append("  E_TARGET.DEPARTMENT AS T_DEPT, ");
        sql.append("  EV.EVAL_ID, ");
        sql.append("  P.PROJECT_NAME, ");
        sql.append("  EV.EVAL_TYPE, ");
        sql.append("  COALESCE(E_PEER.NAME, E_PM.NAME, C.CLIENT_NAME) AS EVALUATOR_NAME, ");
        sql.append("  EV.WORK_SCORE, ");
        sql.append("  EV.WORK_COMMENT, ");
        sql.append("  EV.COMM_SCORE, ");
        sql.append("  EV.COMM_COMMENT ");
        sql.append("FROM EVALUATION EV ");
        sql.append("JOIN EMPLOYEE E_TARGET ON EV.TARGET_EMPLOYEE_ID = E_TARGET.EMPLOYEE_ID ");
        sql.append("JOIN PROJECT P ON EV.PROJECT_ID = P.PROJECT_ID ");
        // 평가자 이름 찾기 (동료/PM/고객)
        sql.append("LEFT JOIN PEER_EVAL PE ON EV.EVAL_ID = PE.EVAL_ID ");
        sql.append("LEFT JOIN EMPLOYEE E_PEER ON PE.EVALUATOR_ID = E_PEER.EMPLOYEE_ID ");
        sql.append("LEFT JOIN PM_EVAL PME ON EV.EVAL_ID = PME.EVAL_ID ");
        sql.append("LEFT JOIN EMPLOYEE E_PM ON PME.PM_ID = E_PM.EMPLOYEE_ID ");
        sql.append("LEFT JOIN CLIENT_EVAL CE ON EV.EVAL_ID = CE.EVAL_ID ");
        sql.append("LEFT JOIN CLIENT C ON CE.CLIENT_ID = C.CLIENT_ID ");
        sql.append("WHERE 1=1 ");

        // 동적 필터 조건 추가
        if (!"ALL".equals(searchType)) {
            sql.append(" AND EV.EVAL_TYPE = ? ");
        }
        if (!"".equals(keyword)) {
            sql.append(" AND (P.PROJECT_NAME LIKE ? OR E_TARGET.NAME LIKE ? OR COALESCE(E_PEER.NAME, E_PM.NAME, C.CLIENT_NAME) LIKE ?) ");
        }
        if (!"".equals(scoreWork)) {
            sql.append(" AND EV.WORK_SCORE = ? ");
        }
        if (!"".equals(scoreComm)) {
            sql.append(" AND EV.COMM_SCORE = ? ");
        }

        // 직원별로 묶어서 보여주기 위해 정렬
        sql.append(" ORDER BY E_TARGET.NAME ASC, EV.EVAL_ID DESC");

        pstmt = con.prepareStatement(sql.toString());

        // 파라미터 바인딩
        int idx = 1;
        if (!"ALL".equals(searchType)) pstmt.setString(idx++, searchType);
        if (!"".equals(keyword)) {
            pstmt.setString(idx++, "%" + keyword + "%");
            pstmt.setString(idx++, "%" + keyword + "%");
            pstmt.setString(idx++, "%" + keyword + "%");
        }
        if (!"".equals(scoreWork)) pstmt.setString(idx++, scoreWork);
        if (!"".equals(scoreComm)) pstmt.setString(idx++, scoreComm);

        rs = pstmt.executeQuery();

        // 데이터 처리 로직: 직원 단위로 그룹화
        String prevEmpId = "";
        String prevEmpName = "";
        String prevEmpDept = "";
        
        // 특정 직원의 평가 목록을 담을 리스트
        List<Map<String, String>> evalList = new ArrayList<>();

        while (rs.next()) {
            String currEmpId = rs.getString("T_ID");
            
            // 직원이 바뀌었을 때 (이전 직원 출력)
            if (!currEmpId.equals(prevEmpId)) {
                if (!prevEmpId.equals("")) {
                    // 출력 함수 호출 (JSP 하단에 헬퍼 코드 없이 직접 구현)
%>
                    <div class="emp-row" onclick="toggleDetail('detail_<%= prevEmpId %>')">
                        <div class="emp-info">
                            <div class="avatar"><%= prevEmpName.substring(0,1) %></div>
                            <div class="text-group">
                                <span class="name"><%= prevEmpName %></span>
                                <span class="dept"><%= prevEmpDept != null ? prevEmpDept : "부서미정" %></span>
                            </div>
                        </div>
                        <div class="count-badge"><%= evalList.size() %>건의 평가</div>
                    </div>

                    <div id="detail_<%= prevEmpId %>" class="detail-container">
                        <table class="detail-table">
                            <thead>
                                <tr>
                                    <th width="5%">ID</th>
                                    <th width="15%">프로젝트</th>
                                    <th width="10%">유형</th>
                                    <th width="10%">평가자</th>
                                    <th width="5%">업무</th>
                                    <th width="20%">업무 내용</th>
                                    <th width="5%">소통</th>
                                    <th width="20%">소통 내용</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for(Map<String,String> eval : evalList) { 
                                    String typeBadgeClass = "";
                                    String typeLabel = "";
                                    if("CLIENT".equals(eval.get("type"))) { typeBadgeClass="badge-client"; typeLabel="고객평가"; }
                                    else if("PM".equals(eval.get("type"))) { typeBadgeClass="badge-pm"; typeLabel="PM평가"; }
                                    else { typeBadgeClass="badge-peer"; typeLabel="동료평가"; }
                                %>
                                <tr>
                                    <td><%= eval.get("id") %></td>
                                    <td class="text-left"><%= eval.get("pName") %></td>
                                    <td><span class="badge <%= typeBadgeClass %>"><%= typeLabel %></span></td>
                                    <td><%= eval.get("evaluator") %></td>
                                    <td><%= eval.get("wScore") %></td>
                                    <td class="text-left"><%= eval.get("wComment") %></td>
                                    <td><%= eval.get("cScore") %></td>
                                    <td class="text-left"><%= eval.get("cComment") %></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
<%
                }
                // 초기화 및 새 직원 정보 설정
                evalList.clear();
                prevEmpId = currEmpId;
                prevEmpName = rs.getString("T_NAME");
                prevEmpDept = rs.getString("T_DEPT");
            }

            // 현재 행의 데이터를 리스트에 추가
            Map<String, String> map = new HashMap<>();
            map.put("id", rs.getString("EVAL_ID"));
            map.put("pName", rs.getString("PROJECT_NAME"));
            map.put("type", rs.getString("EVAL_TYPE"));
            map.put("evaluator", rs.getString("EVALUATOR_NAME"));
            map.put("wScore", rs.getString("WORK_SCORE"));
            map.put("wComment", rs.getString("WORK_COMMENT"));
            map.put("cScore", rs.getString("COMM_SCORE"));
            map.put("cComment", rs.getString("COMM_COMMENT"));
            evalList.add(map);
        }

        // 마지막 직원 출력 처리
        if (!prevEmpId.equals("")) {
%>
            <div class="emp-row" onclick="toggleDetail('detail_<%= prevEmpId %>')">
                <div class="emp-info">
                    <div class="avatar"><%= prevEmpName.substring(0,1) %></div>
                    <div class="text-group">
                        <span class="name"><%= prevEmpName %></span>
                        <span class="dept"><%= prevEmpDept != null ? prevEmpDept : "부서미정" %></span>
                    </div>
                </div>
                <div class="count-badge"><%= evalList.size() %>건의 평가</div>
            </div>

            <div id="detail_<%= prevEmpId %>" class="detail-container">
                <table class="detail-table">
                    <thead>
                        <tr>
                            <th width="5%">ID</th>
                            <th width="15%">프로젝트</th>
                            <th width="10%">유형</th>
                            <th width="10%">평가자</th>
                            <th width="5%">업무</th>
                            <th width="20%">업무 내용</th>
                            <th width="5%">소통</th>
                            <th width="20%">소통 내용</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for(Map<String,String> eval : evalList) { 
                             String typeBadgeClass = "";
                             String typeLabel = "";
                             if("CLIENT".equals(eval.get("type"))) { typeBadgeClass="badge-client"; typeLabel="고객평가"; }
                             else if("PM".equals(eval.get("type"))) { typeBadgeClass="badge-pm"; typeLabel="PM평가"; }
                             else { typeBadgeClass="badge-peer"; typeLabel="동료평가"; }
                        %>
                        <tr>
                            <td><%= eval.get("id") %></td>
                            <td class="text-left"><%= eval.get("pName") %></td>
                            <td><span class="badge <%= typeBadgeClass %>"><%= typeLabel %></span></td>
                            <td><%= eval.get("evaluator") %></td>
                            <td><%= eval.get("wScore") %></td>
                            <td class="text-left"><%= eval.get("wComment") %></td>
                            <td><%= eval.get("cScore") %></td>
                            <td class="text-left"><%= eval.get("cComment") %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
<%
        } else {
%>
            <div style="text-align:center; padding: 40px; color:#8b95a1;">검색 결과가 없습니다.</div>
<%
        }

    } catch(Exception e) {
        e.printStackTrace();
%>
        <div>에러 발생: <%= e.getMessage() %></div>
<%
    } finally {
        if(rs != null) try { rs.close(); } catch(SQLException ex) {}
        if(pstmt != null) try { pstmt.close(); } catch(SQLException ex) {}
        if(con != null) try { con.close(); } catch(SQLException ex) {}
    }
%>
    </div>
</div>

</body>
</html>