package com.debuggeando_ideas.music_app.service;

import com.debuggeando_ideas.music_app.DataDummy;
import com.debuggeando_ideas.music_app.entity.TrackEntity;
import com.debuggeando_ideas.music_app.repository.TrackRepository;
import com.debuggeando_ideas.music_app.service.impl.TrackServiceImpl;

import static org.mockito.Mockito.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.NoSuchElementException;
import java.util.Optional;
import java.util.Set;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.InjectMocks;
import org.mockito.Mock;

public class TrackServiceTest extends ServiceSpec {

    @Mock
    private TrackRepository repositoryMock;

    @InjectMocks
    private TrackServiceImpl trackService;

    private static final Long VALID_ID = 1L;
    private static final Long INVALID_ID = 2L;

    @BeforeEach
    public void setMocks() {
        when(repositoryMock.findById(eq(VALID_ID)))
            .thenReturn(Optional.of(DataDummy.TRACK_1));
        
        when(repositoryMock.findById(eq(INVALID_ID)))
            .thenReturn(Optional.empty());
    }

    @Test
    @DisplayName("findById should works")
    void findById() {
        var result = trackService.findById(VALID_ID);
        assertEquals(DataDummy.TRACK_1, result);

        assertThrows(NoSuchElementException.class, 
            () -> trackService.findById(INVALID_ID));
    }

    @Test
    @DisplayName("getAll should works")
    void getAll() {
        var expected = Set.of(DataDummy.TRACK_4, DataDummy.TRACK_2);
        when(repositoryMock.findAll())
            .thenReturn(expected);
        var result = trackService.getAll();
        assertEquals(2, result.size());
        assertEquals(expected, result);
    }

    @Test
    @DisplayName("save should works")
    void save() {
        trackService.save(DataDummy.TRACK_2);
        verify(repositoryMock, times(1))
            .save(any(TrackEntity.class));
    }

    @Test
    @DisplayName("delete should works")
    void delete() {
        trackService.delete(VALID_ID);
        verify(repositoryMock, times(1))
            .deleteById(eq(VALID_ID));
    }

    @Test
    @DisplayName("update should works")
    void update() {
        when(repositoryMock.existsById(eq(VALID_ID)))
            .thenReturn(true);
        when(repositoryMock.existsById(eq(INVALID_ID)))
            .thenReturn(false);
        
        when(repositoryMock.save(any(TrackEntity.class)))
            .thenReturn(DataDummy.TRACK_2);

        var result = trackService.update(DataDummy.TRACK_1, VALID_ID);
        
        assertEquals(DataDummy.TRACK_2, result);

        assertThrows(NoSuchElementException.class, 
            () -> trackService.update(DataDummy.TRACK_1, INVALID_ID));
        
        verify(repositoryMock, times(2))
            .existsById(anyLong());
    }

}
