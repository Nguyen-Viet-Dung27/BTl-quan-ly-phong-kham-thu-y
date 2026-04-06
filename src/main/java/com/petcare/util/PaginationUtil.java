package com.petcare.util;

/**
 * Pagination helper - calculates page/offset for LIMIT/OFFSET queries.
 */
public class PaginationUtil {

    private int currentPage;
    private int pageSize;
    private int totalRecords;
    private int totalPages;
    private int offset;

    public PaginationUtil(int currentPage, int pageSize, int totalRecords) {
        this.pageSize = pageSize <= 0 ? 10 : pageSize;
        this.totalRecords = totalRecords;
        this.totalPages = (int) Math.ceil((double) totalRecords / this.pageSize);
        this.currentPage = Math.max(1, Math.min(currentPage, Math.max(1, this.totalPages)));
        this.offset = (this.currentPage - 1) * this.pageSize;
    }

    public int getCurrentPage() { return currentPage; }
    public int getPageSize() { return pageSize; }
    public int getTotalRecords() { return totalRecords; }
    public int getTotalPages() { return totalPages; }
    public int getOffset() { return offset; }

    public boolean hasPrevious() { return currentPage > 1; }
    public boolean hasNext() { return currentPage < totalPages; }
    public int getPreviousPage() { return currentPage - 1; }
    public int getNextPage() { return currentPage + 1; }

    public static int parsePage(String param) {
        try { return Integer.parseInt(param); } catch (Exception e) { return 1; }
    }
}
