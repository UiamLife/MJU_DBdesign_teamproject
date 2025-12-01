<%@ page contentType="text/html; charset=utf-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>
<!DOCTYPE html>
<html>
<head>
    <title>근무 시간 관리</title>
    <style>
        /* Toss Style CSS */
        body { margin: 0; padding: 0; background-color: #f2f4f6; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; color: #191f28; }
        .container { max-width: 800px; margin: 40px auto; padding: 0 20px; }
        .card { background: white; border-radius: 24px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; }
        
        /* Filter Section */
        .filter-box { display: flex; flex-direction: column; gap: 20px; }
        .radio-group { display: flex; gap: 10px; flex-wrap: wrap; }
        .radio-label {
            cursor: pointer; padding: 10px 18px; border-radius: 12px; background-color: #f2f4f6; 
            color: #4e5968; font-weight: 600; font-size: 15px; transition: 0.2s;
        }
        input[type="radio"] { display: none; }
        input[type="radio"]:checked + .radio-label { background-color: #3182f6; color: white; }
        
        .input-row { display: flex; flex-wrap: wrap; gap: 15px; align-items: center; justify-content: space-between; }
        .input-group { display: flex; align-items: center; gap: 10px; }
        
        input[type="number"], input[type="date"] {
            padding: 12px; border-radius: 12px; border: 1px solid #d1d6db; font-size: 15px; outline: none; color: #191f28; font-family: inherit;
        }
        input[type="number"] { width: 80px; }
        input[type="date"] { width: 140px; }

        .label-text { font-weight: 600; color: #4e5968; font-size: 15px; }

        button.search-btn {
            background-color: #3182f6; color: white; border: none; padding: 12px 24px; border-radius: 12px;
            font-size: 16px; font-weight: 700; cursor: pointer;
        }
        button.search-btn:hover { background-color: #1b64da; }

        /* Table Section */
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th { text-align: left; color: #8b95a1; font-weight: 500; padding: 12px 8px; border-bottom: 1px solid #e5e8eb; }
        td { padding: 16px 8px; border-bottom: 1px solid #f2f4f6; font-size: 16px; }
        .emp-name { font-weight: 700; font-size: 17px; }
        .emp-dept { font-size: 13px; color: #8b95a1; margin-top: 4px; }
        .work-time { color: #3182f6; font-weight: 700; font-size: 18px; }
        .badge { display: inline-block; padding: 4px 8px; border-radius: 6px; font-size: 12px; font-weight: 600; background-color: #e8f3ff; color: #3182f6; }
        
        /* 클릭 가능한 행 스타일 */
        tr.clickable-row { cursor: pointer; transition: background 0.2s; }
        tr.clickable-row:hover { background-color: #f9fafb; }

        /* Modal Style */
        .modal-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.5); z-index: 1000;
            display: flex; justify-content: center; align-items: center;
        }
        .modal-card {
            background: white; width: 600px; max-height: 80vh; overflow-y: auto;
            border-radius: 24px; padding: 30px; box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            display: flex; flex-direction: column;
        }
        .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; padding-bottom: 15px; border-bottom: 1px solid #f2f4f6; }
        .modal-title { font-size: 20px; font-weight: 700; }
        .close-btn { background: none; border: none; font-size: 24px; cursor: pointer; color: #8b95a1; }
        
        .detail-table th { background-color: #f9fafb; font-size: 14px; text-align: center; }
        .detail-table td { font-size: 14px; text-align: center; padding: 12px; }
        .time-text { font-family: monospace; font-size: 14px; color: #333; }
        
        /* 모달 내 월별 필터 버튼 */
        .month-filter-area { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 15px; padding-bottom: 15px; border-bottom: 1px solid #f2f4f6; }
        .month-btn {
            padding: 8px 14px; border-radius: 20px; border: 1px solid #d1d6db; background: white;
            color: #4e5968; font-size: 13px; font-weight: 600; cursor: pointer; transition: 0.2s;
        }
        .month-btn:hover { background-color: #f2f4f6; }
        .month-btn.active { background-color: #3182f6; color: white; border-color: #3182f6; }
    </style>
    <script>
        // 현재 검색 조건을 유지하면서 상세 페이지(모달) 요청
        function openDetail(empId, empName) {
            var urlParams = new URLSearchParams(window.location.search);
            urlParams.set('selectedEmpId', empId);
            urlParams.set('selectedEmpName', encodeURIComponent(empName)); // 한글 깨짐 방지
            urlParams.delete('selectedMonth'); // 직원 변경 시 월 선택 초기화
            window.location.search = urlParams.toString();
        }
        
        // 모달 내부에서 월 선택 시 호출
        function filterMonth(month) {
            var urlParams = new URLSearchParams(window.location.search);
            if(month === 'ALL') {
                urlParams.delete('selectedMonth');
            } else {
                urlParams.set('selectedMonth', month);
            }
            window.location.search = urlParams.toString();
        }

        // 모달 닫기 (파라미터 제거)
        function closeModal() {
            var urlParams = new URLSearchParams(window.location.search);
            urlParams.delete('selectedEmpId');
            urlParams.delete('selectedEmpName');
            urlParams.delete('selectedMonth');
            window.location.search = urlParams.toString();
        }
    </script>
</head>
<body>
<%
    request.setCharacterEncoding("utf-8");
    // 파라미터 받기
    String dept = request.getParameter("dept");
    String minHoursStr = request.getParameter("minHours");
    String startDate = request.getParameter("startDate");
    String endDate = request.getParameter("endDate");
    
    // 상세 조회를 위한 파라미터
    String selectedEmpId = request.getParameter("selectedEmpId");
    String selectedEmpName = request.getParameter("selectedEmpName");
    String selectedMonth = request.getParameter("selectedMonth"); // 월별 필터
    
    int minHours = (minHoursStr == null || minHoursStr.equals("")) ? 0 : Integer.parseInt(minHoursStr);
%>

    <div class="container">
        <div class="card">
            <h2>📊 부서별 근무 시간 조회</h2>
            <form action="workHours2.jsp" method="get">
                <div class="filter-box">
                    <div class="radio-group">
                        <label>
                            <input type="radio" name="dept" value="ALL" <%= "ALL".equals(dept) || dept == null ? "checked" : "" %>>
                            <span class="radio-label">전체</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="MANAGEMENT" <%= "MANAGEMENT".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">경영관리</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="MARKETING" <%= "MARKETING".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">마케팅</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="RESEARCH" <%= "RESEARCH".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">연구소</span>
                        </label>
                        <label>
                            <input type="radio" name="dept" value="DEVELOPMENT" <%= "DEVELOPMENT".equals(dept) ? "checked" : "" %>>
                            <span class="radio-label">개발팀</span>
                        </label>
                    </div>

                    <div class="input-row">
                        <div class="input-group">
                            <span class="label-text">기간:</span>
                            <input type="date" name="startDate" value="<%= startDate == null ? "" : startDate %>">
                            <span class="label-text">~</span>
                            <input type="date" name="endDate" value="<%= endDate == null ? "" : endDate %>">
                        </div>

                        <div class="input-group">
                            <span class="label-text">최소:</span>
                            <input type="number" name="minHours" value="<%= minHours == 0 ? "" : minHours %>" placeholder="0">
                            <span class="label-text">H 이상</span>
                            <button type="submit" class="search-btn">조회</button>
                        </div>
                    </div>
                </div>
            </form>
        </div>

        <div class="card">
            <table>
                <thead>
                    <tr>
                        <th>직원 정보</th>
                        <th style="text-align: right;">총 근무 시간</th>
                        <th style="text-align: right;">상태</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection conn = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;
                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

                        // 1. 목록 조회 SQL
                        String sql = "SELECT E.EMPLOYEE_ID, E.NAME, E.DEPARTMENT, ROUND(SUM((A.TIME_OUT - A.TIME_IN) * 24), 1) AS TOTAL " +
                                     "FROM EMPLOYEE E " +
                                     "JOIN ATTENDANCE A ON E.EMPLOYEE_ID = A.EMPLOYEE_ID " +
                                     "WHERE A.TIME_IN IS NOT NULL AND A.TIME_OUT IS NOT NULL ";
                        
                        if(dept != null && !dept.equals("ALL")) { sql += "AND E.DEPARTMENT = ? "; }
                        if(startDate != null && !startDate.equals("")) { sql += "AND A.WORK_DATE >= TO_DATE(?, 'YYYY-MM-DD') "; }
                        if(endDate != null && !endDate.equals("")) { sql += "AND A.WORK_DATE <= TO_DATE(?, 'YYYY-MM-DD') "; }
                        
                        sql += "GROUP BY E.EMPLOYEE_ID, E.NAME, E.DEPARTMENT " +
                               "HAVING ROUND(SUM((A.TIME_OUT - A.TIME_IN) * 24), 1) >= ? " +
                               "ORDER BY TOTAL DESC";
                               
                        pstmt = conn.prepareStatement(sql);
                        
                        int paramIndex = 1;
                        if(dept != null && !dept.equals("ALL")) { pstmt.setString(paramIndex++, dept); }
                        if(startDate != null && !startDate.equals("")) { pstmt.setString(paramIndex++, startDate); }
                        if(endDate != null && !endDate.equals("")) { pstmt.setString(paramIndex++, endDate); }
                        pstmt.setInt(paramIndex, minHours);

                        rs = pstmt.executeQuery();
                        boolean hasData = false;
                        
                        while(rs.next()) {
                            hasData = true;
                            double total = rs.getDouble("TOTAL");
                            String empId = rs.getString("EMPLOYEE_ID");
                            String empName = rs.getString("NAME");
                %>
                    <tr class="clickable-row" onclick="openDetail('<%= empId %>', '<%= empName %>')">
                        <td>
                            <div class="emp-name"><%= empName %></div>
                            <div class="emp-dept"><%= rs.getString("DEPARTMENT") %></div>
                        </td>
                        <td style="text-align: right;">
                            <span class="work-time"><%= total %>H</span>
                        </td>
                        <td style="text-align: right;">
                            <% if(total >= 160) { %> 
                                <span class="badge" style="background:#e8f3ff; color:#3182f6;">초과근무</span>
                            <% } else { %>
                                <span class="badge" style="background:#f2f4f6; color:#4e5968;">정상</span>
                            <% } %>
                        </td>
                    </tr>
                <%
                        }
                        if(!hasData) {
                            out.println("<tr><td colspan='3' style='text-align:center; padding:30px; color:#8b95a1;'>조건에 맞는 데이터가 없습니다.</td></tr>");
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rs!=null) rs.close();
                        if(pstmt!=null) pstmt.close();
                        if(conn!=null) conn.close();
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>

    <% if(selectedEmpId != null) { %>
    <div class="modal-overlay" onclick="if(event.target === this) closeModal()">
        <div class="modal-card">
            <div class="modal-header">
                <div class="modal-title"><%= java.net.URLDecoder.decode(selectedEmpName, "UTF-8") %> 님의 근무 상세</div>
                <button class="close-btn" onclick="closeModal()">×</button>
            </div>
            
            <div class="month-filter-area">
                <button class="month-btn <%= selectedMonth == null ? "active" : "" %>" onclick="filterMonth('ALL')">전체</button>
                <%
                    Connection connMonth = null;
                    PreparedStatement pstmtMonth = null;
                    ResultSet rsMonth = null;
                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        connMonth = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");
                        
                        // 근무 기록이 있는 월 조회 (중복 제거)
                        String monthSql = "SELECT DISTINCT TO_CHAR(WORK_DATE, 'YYYY-MM') AS YM " +
                                          "FROM ATTENDANCE WHERE EMPLOYEE_ID = ? ORDER BY YM DESC";
                        pstmtMonth = connMonth.prepareStatement(monthSql);
                        pstmtMonth.setString(1, selectedEmpId);
                        rsMonth = pstmtMonth.executeQuery();
                        
                        while(rsMonth.next()) {
                            String ym = rsMonth.getString("YM");
                            boolean isActive = ym.equals(selectedMonth);
                %>
                    <button class="month-btn <%= isActive ? "active" : "" %>" onclick="filterMonth('<%= ym %>')"><%= ym %></button>
                <%
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rsMonth!=null) rsMonth.close();
                        if(pstmtMonth!=null) pstmtMonth.close();
                        if(connMonth!=null) connMonth.close();
                    }
                %>
            </div>

            <table class="detail-table" style="width:100%; border-collapse:collapse;">
                <thead>
                    <tr>
                        <th>날짜</th>
                        <th>출근 시간</th>
                        <th>퇴근 시간</th>
                        <th>근무 시간</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection connDetail = null;
                    PreparedStatement pstmtDetail = null;
                    ResultSet rsDetail = null;
                    try {
                        Class.forName("oracle.jdbc.driver.OracleDriver");
                        connDetail = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");
                        
                        // 상세 조회 SQL
                        // 1. 선택된 월이 있으면 해당 월만 조회
                        // 2. 선택된 월이 없으면(ALL) 기존 검색 기간 조건(startDate, endDate)을 따름
                        String detailSql = "SELECT TO_CHAR(WORK_DATE, 'YYYY-MM-DD') AS W_DATE, " +
                                           "       TO_CHAR(TIME_IN, 'HH24:MI') AS T_IN, " +
                                           "       TO_CHAR(TIME_OUT, 'HH24:MI') AS T_OUT, " +
                                           "       ROUND((TIME_OUT - TIME_IN) * 24, 1) AS HOURS " +
                                           "FROM ATTENDANCE " +
                                           "WHERE EMPLOYEE_ID = ? " +
                                           "AND TIME_IN IS NOT NULL ";

                        if(selectedMonth != null && !selectedMonth.isEmpty()) {
                            // 특정 월 선택 시 (기간 필터 무시하고 해당 월 전체 조회)
                            detailSql += "AND TO_CHAR(WORK_DATE, 'YYYY-MM') = ? ";
                        } else {
                            // 전체(ALL) 선택 시 -> 메인 화면의 기간 필터 적용
                            if(startDate != null && !startDate.equals("")) { detailSql += "AND WORK_DATE >= TO_DATE(?, 'YYYY-MM-DD') "; }
                            if(endDate != null && !endDate.equals("")) { detailSql += "AND WORK_DATE <= TO_DATE(?, 'YYYY-MM-DD') "; }
                        }
                        
                        detailSql += "ORDER BY WORK_DATE DESC";

                        pstmtDetail = connDetail.prepareStatement(detailSql);
                        int idx = 1;
                        pstmtDetail.setString(idx++, selectedEmpId);
                        
                        if(selectedMonth != null && !selectedMonth.isEmpty()) {
                            pstmtDetail.setString(idx++, selectedMonth);
                        } else {
                            if(startDate != null && !startDate.equals("")) { pstmtDetail.setString(idx++, startDate); }
                            if(endDate != null && !endDate.equals("")) { pstmtDetail.setString(idx++, endDate); }
                        }

                        rsDetail = pstmtDetail.executeQuery();
                        boolean hasDetail = false;
                        
                        while(rsDetail.next()) {
                            hasDetail = true;
                %>
                        <tr>
                            <td><%= rsDetail.getString("W_DATE") %></td>
                            <td class="time-text"><%= rsDetail.getString("T_IN") != null ? rsDetail.getString("T_IN") : "-" %></td>
                            <td class="time-text"><%= rsDetail.getString("T_OUT") != null ? rsDetail.getString("T_OUT") : "-" %></td>
                            <td><span style="font-weight:bold; color:#3182f6;"><%= rsDetail.getString("HOURS") != null ? rsDetail.getString("HOURS") : "0" %>H</span></td>
                        </tr>
                <%
                        }
                        if(!hasDetail) {
                            out.println("<tr><td colspan='4' style='padding:20px; color:#8b95a1;'>근무 기록이 없습니다.</td></tr>");
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rsDetail!=null) rsDetail.close();
                        if(pstmtDetail!=null) pstmtDetail.close();
                        if(connDetail!=null) connDetail.close();
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
    <% } %>

</body>
</html>