<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8"%>

<%
    // 1. 요청 파라미터 받기 (검색 조건 유지)
    request.setCharacterEncoding("UTF-8");
    String searchStart = request.getParameter("searchStart");
    String searchEnd = request.getParameter("searchEnd");
    String keyword = request.getParameter("keyword");
    String searchRole = request.getParameter("searchRole");
    
    // 2. 직원 상세 조회를 위한 파라미터
    String selectedEmpId = request.getParameter("selectedEmpId");
    String selectedEmpName = request.getParameter("selectedEmpName");

    // null 처리
    if (keyword == null) keyword = "";
    if (searchRole == null) searchRole = "";
    
    // 쿼리 스트링 생성 (페이지 이동 시 검색 조건 유지용)
    String queryStr = "";
    if(searchStart != null) queryStr += "&searchStart=" + searchStart;
    if(searchEnd != null) queryStr += "&searchEnd=" + searchEnd;
    if(!keyword.equals("")) queryStr += "&keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8");
    if(!searchRole.equals("")) queryStr += "&searchRole=" + searchRole;
%>

<html>
<head>
    <title>프로젝트 관리</title>
    <style>
        /* Toss Style CSS 기반 */
        body { margin: 0; padding: 0; background-color: #f2f4f6; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; color: #191f28; }
        .container { max-width: 900px; margin: 40px auto; padding: 0 20px; }
        
        /* 공통 카드 스타일 */
        .card { background: white; border-radius: 24px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; color: #191f28; }

        /* 검색 필터 섹션 */
        .filter-section { display: flex; flex-direction: column; gap: 15px; }
        .filter-row { display: flex; gap: 12px; flex-wrap: wrap; align-items: center; }
        label { font-size: 14px; font-weight: 600; color: #4e5968; margin-right: 5px; }
        input[type="text"], input[type="date"], select {
            padding: 12px 16px; border-radius: 12px; border: 1px solid #d1d6db; 
            font-size: 15px; background-color: white; outline: none; transition: 0.2s;
        }
        input:focus, select:focus { border-color: #3182f6; box-shadow: 0 0 0 2px rgba(49, 130, 246, 0.1); }
        button.action-btn { 
            background: #3182f6; color: white; border: none; padding: 12px 24px; 
            border-radius: 12px; font-weight: bold; cursor: pointer; font-size: 15px;
            transition: background 0.2s;
        }
        button.action-btn:hover { background: #1b64da; }

        /* 프로젝트 리스트 아이템 */
        .project-item { 
            display: flex; justify-content: space-between; align-items: center; 
            padding: 20px 10px; border-bottom: 1px solid #f2f4f6; cursor: pointer; 
            transition: background 0.2s; border-radius: 12px;
        }
        .project-item:hover { background-color: #f9fafb; }
        
        .p-info { display: flex; flex-direction: column; gap: 5px; }
        .p-name { font-size: 17px; font-weight: 700; color: #191f28; display: flex; align-items: center; gap: 8px;}
        .p-dates { font-size: 13px; color: #8b95a1; }
        .p-meta { display: flex; align-items: center; gap: 15px; }
        .member-count { background-color: #f2f4f6; color: #4e5968; padding: 6px 12px; border-radius: 16px; font-size: 13px; font-weight: 600; }

        /* 상태 뱃지 스타일 */
        .status-badge { font-size: 12px; padding: 4px 8px; border-radius: 6px; font-weight: bold; }
        .status-plan { background-color: #f2f4f6; color: #4e5968; } /* 계획: 회색 */
        .status-ing { background-color: #e8f3ff; color: #3182f6; }   /* 진행: 파랑 */
        .status-done { background-color: #e5fae6; color: #159a43; }  /* 완료: 초록 */

        /* 멤버 리스트 상세 */
        .member-container { display: none; background-color: #f9fafb; padding: 20px; border-radius: 16px; margin-top: 5px; margin-bottom: 15px; }
        .member-table { width: 100%; border-collapse: collapse; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 1px 2px rgba(0,0,0,0.05); }
        .member-table th { background: #f2f4f6; color: #6b7684; font-weight: 600; padding: 10px; font-size: 13px; text-align: center; }
        .member-table td { padding: 12px; border-bottom: 1px solid #eee; font-size: 14px; color: #333; text-align: center; }
        
        /* 멤버 행 클릭 효과 */
        .member-row { cursor: pointer; transition: background 0.2s; }
        .member-row:hover { background-color: #f2f8ff; }

        /* 직무 뱃지 */
        .role-badge { padding: 4px 8px; border-radius: 6px; font-size: 12px; font-weight: bold; }
        .role-PM { background: #fee2e2; color: #b91c1c; } 
        .role-PL { background: #ffedd5; color: #c2410c; }
        .role-DE { background: #dbeafe; color: #1e40af; }
        .role-QA { background: #dcfce7; color: #15803d; }
        .role-other { background: #f3f4f6; color: #374151; }

        /* 모달 스타일 */
        .modal-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.5); z-index: 1000;
            display: flex; justify-content: center; align-items: center;
        }
        .modal-card {
            background: white; width: 600px; max-height: 90vh; overflow-y: auto;
            border-radius: 24px; padding: 30px; box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            position: relative; animation: slideUp 0.3s ease-out;
        }
        @keyframes slideUp { from { transform: translateY(20px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
        
        .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #f2f4f6; padding-bottom: 15px; }
        .modal-title { font-size: 20px; font-weight: 700; }
        .close-btn { background: none; border: none; font-size: 24px; cursor: pointer; color: #8b95a1; }
        
        .section-title { font-size: 16px; font-weight: 700; margin-top: 20px; margin-bottom: 10px; color: #333; }
        .skill-tags { display: flex; flex-wrap: wrap; gap: 8px; }
        .skill-tag { background: #f2f4f6; padding: 6px 12px; border-radius: 8px; font-size: 14px; color: #4e5968; border: 1px solid #d1d6db; }
        .skill-level { color: #3182f6; font-weight: bold; margin-left: 4px; }

    </style>
    
    <script>
        function toggleMembers(rowId) {
            var row = document.getElementById(rowId);
            if (row.style.display === "none" || row.style.display === "") {
                row.style.display = "block";
            } else {
                row.style.display = "none";
            }
        }
        
        // 직원 클릭 시 모달 오픈 (페이지 리로드 방식)
        function openEmpDetail(empId, empName) {
            // 현재 URL의 검색 파라미터를 유지하면서 직원 ID 추가
            var currentQuery = "<%= queryStr %>";
            location.href = "manageProject.jsp?selectedEmpId=" + empId + "&selectedEmpName=" + encodeURIComponent(empName) + currentQuery;
        }

        // 모달 닫기
        function closeModal() {
            var currentQuery = "<%= queryStr %>";
            location.href = "manageProject.jsp?" + currentQuery.substring(1); // 맨 앞 & 제거
        }
    </script>
</head>

<body>

<div class="container">
    <h2>프로젝트 수행 현황</h2>

    <div class="card">
        <form method="get">
            <div class="filter-section">
                <div class="filter-row">
                    <label>기간</label>
                    <input type="date" name="searchStart" value="<%= searchStart != null ? searchStart : "" %>">
                    <span style="color:#8b95a1">~</span>
                    <input type="date" name="searchEnd" value="<%= searchEnd != null ? searchEnd : "" %>">
                </div>
                
                <div class="filter-row" style="justify-content: space-between;">
                    <div style="display:flex; align-items:center; gap:10px; flex:1;">
                        <label>검색</label>
                        <input type="text" name="keyword" placeholder="프로젝트 / 직원 / 발주처" value="<%= keyword %>" style="flex:1; max-width:250px;">
                        
                        <label style="margin-left:10px;">직무</label>
                        <select name="searchRole">
                            <option value="">전체</option>
                            <option value="PM" <%= "PM".equals(searchRole) ? "selected" : "" %>>PM</option>
                            <option value="PL" <%= "PL".equals(searchRole) ? "selected" : "" %>>PL</option>
                            <option value="DE" <%= "DE".equals(searchRole) ? "selected" : "" %>>DE</option>
                            <option value="PR" <%= "PR".equals(searchRole) ? "selected" : "" %>>PR</option>
                            <option value="QA" <%= "QA".equals(searchRole) ? "selected" : "" %>>QA</option>
                            <option value="AN" <%= "AN".equals(searchRole) ? "selected" : "" %>>AN</option>
                            <option value="TE" <%= "TE".equals(searchRole) ? "selected" : "" %>>TE</option>
                        </select>
                    </div>
                    
                    <button type="submit" class="action-btn">조회하기</button>
                </div>
            </div>
        </form>
    </div>

    <div class="card" style="padding-top:10px;">
<%
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

        StringBuilder sql = new StringBuilder();
        // [수정] C.CLIENT_NAME 추가
        sql.append("SELECT P.PROJECT_ID, P.PROJECT_NAME, C.CLIENT_NAME, ");
        sql.append("       TO_CHAR(P.START_DATE, 'YYYY-MM-DD') AS P_START, ");
        sql.append("       TO_CHAR(P.END_DATE, 'YYYY-MM-DD') AS P_END, ");
        // 프로젝트 상태 로직
        sql.append("       CASE ");
        sql.append("         WHEN TRUNC(SYSDATE) < P.START_DATE THEN '계획' ");
        sql.append("         WHEN P.END_DATE IS NOT NULL AND TRUNC(SYSDATE) > P.END_DATE THEN '완료' ");
        sql.append("         ELSE '진행' ");
        sql.append("       END AS STATUS, ");
        sql.append("       E.EMPLOYEE_ID AS EMP_ID, ");
        sql.append("       E.NAME AS EMP_NAME, ");
        sql.append("       PM.ROLE_NAME AS ROLE, ");
        sql.append("       TO_CHAR(PM.START_DATE, 'YYYY-MM-DD') AS PM_START, ");
        sql.append("       TO_CHAR(PM.END_DATE, 'YYYY-MM-DD') AS PM_END ");
        sql.append("FROM PROJECT P ");
        // [수정] CLIENT 테이블 조인
        sql.append("JOIN CLIENT C ON P.CLIENT_ID = C.CLIENT_ID ");
        sql.append("JOIN PROJECT_MEMBER PM ON P.PROJECT_ID = PM.PROJECT_ID ");
        sql.append("JOIN EMPLOYEE E ON PM.EMPLOYEE_ID = E.EMPLOYEE_ID ");
        sql.append("WHERE 1=1 ");

        if (searchStart != null && !searchStart.equals("")) {
            sql.append(" AND P.END_DATE >= TO_DATE(?, 'YYYY-MM-DD') ");
        }
        if (searchEnd != null && !searchEnd.equals("")) {
            sql.append(" AND P.START_DATE <= TO_DATE(?, 'YYYY-MM-DD') ");
        }
        if (!keyword.equals("")) {
            // [수정] 발주처명(CLIENT_NAME)으로도 검색 가능하게 추가
            sql.append(" AND (P.PROJECT_NAME LIKE ? OR E.NAME LIKE ? OR C.CLIENT_NAME LIKE ?) ");
        }
        if (!searchRole.equals("")) {
            sql.append(" AND PM.ROLE_NAME = ? ");
        }

        sql.append("ORDER BY P.PROJECT_ID, CASE PM.ROLE_NAME WHEN 'PM' THEN 1 WHEN 'PL' THEN 2 ELSE 3 END, E.NAME");

        pstmt = con.prepareStatement(sql.toString());

        int paramIndex = 1;
        if (searchStart != null && !searchStart.equals("")) pstmt.setString(paramIndex++, searchStart);
        if (searchEnd != null && !searchEnd.equals("")) pstmt.setString(paramIndex++, searchEnd);
        if (!keyword.equals("")) {
            pstmt.setString(paramIndex++, "%" + keyword + "%");
            pstmt.setString(paramIndex++, "%" + keyword + "%");
            // [수정] 발주처 파라미터 추가
            pstmt.setString(paramIndex++, "%" + keyword + "%");
        }
        if (!searchRole.equals("")) pstmt.setString(paramIndex++, searchRole);

        rs = pstmt.executeQuery();

        String prevProjectId = "";
        List<Map<String, String>> memberList = new ArrayList<>();
        Map<String, String> projectInfo = new HashMap<>();
        boolean hasData = false;

        while (rs.next()) {
            hasData = true;
            String currProjectId = rs.getString("PROJECT_ID");

            if (!currProjectId.equals(prevProjectId)) {
                if (!prevProjectId.equals("")) {
%>
                    <div class="project-item" onclick="toggleMembers('mem_<%= projectInfo.get("id") %>')">
                        <div class="p-info">
                            <span class="p-name">
                                <%= projectInfo.get("name") %>
                                <% 
                                    String status = projectInfo.get("status");
                                    String statusClass = "status-ing";
                                    if("계획".equals(status)) statusClass = "status-plan";
                                    else if("완료".equals(status)) statusClass = "status-done";
                                %>
                                <span class="status-badge <%= statusClass %>"><%= status %></span>
                            </span>
                            <span class="p-dates">
                                <span style="font-weight:600; color:#4e5968; margin-right:5px;"><%= projectInfo.get("client") %></span>
                                <span style="color:#d1d6db;">|</span>
                                <%= projectInfo.get("start") %> ~ <%= projectInfo.get("end") != null ? projectInfo.get("end") : "진행중" %>
                            </span>
                        </div>
                        <div class="p-meta">
                            <span class="member-count">팀원 <%= memberList.size() %>명</span>
                            <span style="color:#b0b8c1;">▼</span>
                        </div>
                    </div>

                    <div id="mem_<%= projectInfo.get("id") %>" class="member-container">
                        <table class="member-table">
                            <thead>
                                <tr>
                                    <th width="20%">직원명</th> <th width="20%">직무</th> <th width="30%">투입 시작</th> <th width="30%">투입 종료</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for(Map<String, String> member : memberList) { 
                                    String role = member.get("role");
                                    String roleClass = "role-other";
                                    if("PM".equals(role)) roleClass = "role-PM";
                                    else if("PL".equals(role)) roleClass = "role-PL";
                                    else if("DE".equals(role)) roleClass = "role-DE";
                                    else if("QA".equals(role)) roleClass = "role-QA";
                                %>
                                <tr class="member-row" onclick="openEmpDetail('<%= member.get("id") %>', '<%= member.get("name") %>')">
                                    <td><%= member.get("name") %></td>
                                    <td><span class="role-badge <%= roleClass %>"><%= role %></span></td>
                                    <td><%= member.get("start") %></td>
                                    <td><%= member.get("end") != null ? member.get("end") : "-" %></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
<%
                }
                memberList.clear();
                projectInfo.put("id", currProjectId);
                projectInfo.put("name", rs.getString("PROJECT_NAME"));
                // [수정] 발주처명 저장
                projectInfo.put("client", rs.getString("CLIENT_NAME"));
                projectInfo.put("start", rs.getString("P_START"));
                projectInfo.put("end", rs.getString("P_END"));
                projectInfo.put("status", rs.getString("STATUS"));
                prevProjectId = currProjectId;
            }

            Map<String, String> member = new HashMap<>();
            member.put("id", rs.getString("EMP_ID"));
            member.put("name", rs.getString("EMP_NAME"));
            member.put("role", rs.getString("ROLE"));
            member.put("start", rs.getString("PM_START"));
            member.put("end", rs.getString("PM_END"));
            memberList.add(member);
        }

        // 마지막 프로젝트 출력
        if (hasData) {
%>
            <div class="project-item" onclick="toggleMembers('mem_<%= projectInfo.get("id") %>')">
                <div class="p-info">
                    <span class="p-name">
                        <%= projectInfo.get("name") %>
                        <% 
                            String status = projectInfo.get("status");
                            String statusClass = "status-ing";
                            if("계획".equals(status)) statusClass = "status-plan";
                            else if("완료".equals(status)) statusClass = "status-done";
                        %>
                        <span class="status-badge <%= statusClass %>"><%= status %></span>
                    </span>
                    <span class="p-dates">
                        <span style="font-weight:600; color:#4e5968; margin-right:5px;"><%= projectInfo.get("client") %></span>
                        <span style="color:#d1d6db;">|</span>
                        <%= projectInfo.get("start") %> ~ <%= projectInfo.get("end") != null ? projectInfo.get("end") : "진행중" %>
                    </span>
                </div>
                <div class="p-meta">
                    <span class="member-count">팀원 <%= memberList.size() %>명</span>
                    <span style="color:#b0b8c1;">▼</span>
                </div>
            </div>
            <div id="mem_<%= projectInfo.get("id") %>" class="member-container">
                <table class="member-table">
                    <thead>
                        <tr>
                            <th>직원명</th> <th>직무</th> <th>투입 시작</th> <th>투입 종료</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for(Map<String, String> member : memberList) { 
                             String role = member.get("role");
                             String roleClass = "role-other";
                             if("PM".equals(role)) roleClass = "role-PM";
                             else if("PL".equals(role)) roleClass = "role-PL";
                             else if("DE".equals(role)) roleClass = "role-DE";
                             else if("QA".equals(role)) roleClass = "role-QA";
                        %>
                        <tr class="member-row" onclick="openEmpDetail('<%= member.get("id") %>', '<%= member.get("name") %>')">
                            <td><%= member.get("name") %></td>
                            <td><span class="role-badge <%= roleClass %>"><%= role %></span></td>
                            <td><%= member.get("start") %></td>
                            <td><%= member.get("end") != null ? member.get("end") : "-" %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
<%
        } else {
%>
            <div style="text-align:center; padding: 50px; color: #8b95a1;">검색 결과가 없습니다.</div>
<%
        }

    } catch(Exception e) {
        e.printStackTrace();
%>
        <div style="color:red; padding:20px;">에러 발생: <%= e.getMessage() %></div>
<%
    } finally {
        if(rs != null) try { rs.close(); } catch(SQLException ex) {}
        if(pstmt != null) try { pstmt.close(); } catch(SQLException ex) {}
        if(con != null) try { con.close(); } catch(SQLException ex) {}
    }
%>
    </div>
</div>

<% if (selectedEmpId != null) { %>
<div class="modal-overlay" onclick="if(event.target === this) closeModal()">
    <div class="modal-card">
        <div class="modal-header">
            <div class="modal-title"><%= selectedEmpName %>님의 상세 정보</div>
            <button class="close-btn" onclick="closeModal()">×</button>
        </div>

        <div class="section-title">🛠 보유 기술</div>
        <div class="skill-tags">
<%
    PreparedStatement pstmtSkill = null;
    ResultSet rsSkill = null;
    try {
        con = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");
        String sqlSkill = "SELECT S.SKILL_NAME, DS.SKILL_LEVEL " +
                          "FROM DEVELOPER_SKILL DS " +
                          "JOIN SKILL S ON DS.SKILL_ID = S.SKILL_ID " +
                          "WHERE DS.EMPLOYEE_ID = ? ORDER BY S.SKILL_NAME";
        pstmtSkill = con.prepareStatement(sqlSkill);
        pstmtSkill.setString(1, selectedEmpId);
        rsSkill = pstmtSkill.executeQuery();
        
        boolean hasSkill = false;
        while(rsSkill.next()) {
            hasSkill = true;
%>
            <div class="skill-tag">
                <%= rsSkill.getString("SKILL_NAME") %> 
                <span class="skill-level"><%= rsSkill.getString("SKILL_LEVEL") %></span>
            </div>
<%
        }
        if(!hasSkill) { out.print("<div style='color:#8b95a1; font-size:14px;'>등록된 기술이 없습니다.</div>"); }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(rsSkill != null) rsSkill.close();
        if(pstmtSkill != null) pstmtSkill.close();
        if(con != null) con.close();
    }
%>
        </div>

        <div class="section-title">📂 프로젝트 참여 이력</div>
        <table class="member-table" style="box-shadow:none; border: 1px solid #eee;">
            <thead>
                <tr>
                    <th style="background:#fff;">프로젝트명</th>
                    <th style="background:#fff;">기간</th>
                    <th style="background:#fff;">직무</th>
                </tr>
            </thead>
            <tbody>
<%
    PreparedStatement pstmtHist = null;
    ResultSet rsHist = null;
    try {
        con = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");
        String sqlHist = "SELECT P.PROJECT_NAME, PM.ROLE_NAME, " +
                         "       TO_CHAR(PM.START_DATE, 'YYYY.MM.DD') AS S_DATE, " +
                         "       TO_CHAR(PM.END_DATE, 'YYYY.MM.DD') AS E_DATE " +
                         "FROM PROJECT_MEMBER PM " +
                         "JOIN PROJECT P ON PM.PROJECT_ID = P.PROJECT_ID " +
                         "WHERE PM.EMPLOYEE_ID = ? " +
                         "ORDER BY PM.START_DATE DESC";
        pstmtHist = con.prepareStatement(sqlHist);
        pstmtHist.setString(1, selectedEmpId);
        rsHist = pstmtHist.executeQuery();
        
        boolean hasHistory = false;
        while(rsHist.next()) {
            hasHistory = true;
            String eDate = rsHist.getString("E_DATE");
%>
                <tr>
                    <td><%= rsHist.getString("PROJECT_NAME") %></td>
                    <td style="font-size:13px; color:#6b7684;">
                        <%= rsHist.getString("S_DATE") %> ~ <%= eDate != null ? eDate : "진행중" %>
                    </td>
                    <td><%= rsHist.getString("ROLE_NAME") %></td>
                </tr>
<%
        }
        if(!hasHistory) { out.print("<tr><td colspan='3' style='color:#8b95a1;'>참여 이력이 없습니다.</td></tr>"); }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(rsHist != null) rsHist.close();
        if(pstmtHist != null) pstmtHist.close();
        if(con != null) con.close();
    }
%>
            </tbody>
        </table>

    </div>
</div>
<% } %>

</body>
</html>