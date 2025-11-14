package com.debuggeando_ideas.music_app.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.mock.mockito.MockBean;

import com.debuggeando_ideas.music_app.DataDummy;
import com.debuggeando_ideas.music_app.entity.AlbumEntity;
import com.debuggeando_ideas.music_app.repository.AlbumRepository;
import com.debuggeando_ideas.music_app.repository.RecordCompanyRepository;
import com.debuggeando_ideas.music_app.repository.TrackRepository;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

import java.util.Collections;
import java.util.List;
import java.util.NoSuchElementException;
import java.util.Optional;
import java.util.Set;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.*;

import static org.junit.jupiter.api.Assertions.*;

public class AlbumServiceTest extends ServiceSpec {

    @MockBean
    private AlbumRepository albumRepositoryMock;
	@MockBean
    private TrackRepository trackRepositoryMock;
	@MockBean
    private RecordCompanyRepository recordCompanyRepositoryMock;

    @Autowired
    private IAlbumService albumService;

    private static final Long VALID_ID = 1L;
    private static final Long INVALID_ID = 2L;

    @BeforeEach
    public void setMocks() {
        when(albumRepositoryMock.findById(eq(VALID_ID)))
            .thenReturn(Optional.of(DataDummy.ALBUM));
        
        when(albumRepositoryMock.findById(eq(INVALID_ID)))
            .thenReturn(Optional.empty());

        when(albumRepositoryMock.save(any(AlbumEntity.class)))
            .thenReturn(DataDummy.ALBUM);
    }

    @AfterEach
    void resetMocks() {
        reset(albumRepositoryMock);
    }

    @Test
    @DisplayName("findById should works")
    void findById() {
        var result = albumService.findById(VALID_ID);
        verify(albumRepositoryMock, times(1))
            .findById(eq(VALID_ID));
        assertEquals(DataDummy.ALBUM_DTO, result);

        assertThrows(NoSuchElementException.class, 
            () -> albumService.findById(INVALID_ID));
    }

    @Test
    @DisplayName("getAll should works")
    void getAll() {
        when(albumRepositoryMock.findAll())
            .thenReturn(Collections.emptyList());
        
        assertThrows(NoSuchElementException.class, 
            () -> albumService.getAll());

        when(albumRepositoryMock.findAll())
            .thenReturn(List.of(DataDummy.ALBUM));
        
        var result = albumService.getAll();
        assertFalse(result.isEmpty());
        assertEquals(1, result.size());

        verify(albumRepositoryMock, times(2))
            .findAll();
    }

    @Test
    @DisplayName("save should works")
    void save() {
        when(recordCompanyRepositoryMock.findById(anyString()))
            .thenReturn(Optional.of(DataDummy.RECORD_COMPANY));

        var result = albumService.save(DataDummy.ALBUM_DTO);
        assertEquals(DataDummy.ALBUM_DTO, result);

        verify(recordCompanyRepositoryMock, times(1))
            .findById(anyString());
        verify(albumRepositoryMock, times(1))
            .save(any(AlbumEntity.class));
    }

    @Test
    @DisplayName("delete should works")
    void delete() {
        albumService.delete(VALID_ID);
        verify(albumRepositoryMock, times(1))
            .deleteById(eq(VALID_ID));
        
        assertThrows(NoSuchElementException.class, 
            () -> albumService.delete(INVALID_ID)
        );
        verify(albumRepositoryMock, never())
                    .deleteById(eq(INVALID_ID));
    }

    @Test
    @DisplayName("update should works")
    void update() {
        when(recordCompanyRepositoryMock.findById(anyString()))
            .thenReturn(Optional.of(DataDummy.RECORD_COMPANY));

        var result = albumService.update(DataDummy.ALBUM_DTO, VALID_ID);
        assertEquals(DataDummy.ALBUM_DTO, result);

        verify(albumRepositoryMock, times(1))
            .save(eq(DataDummy.ALBUM));
    }

    @Test
    @DisplayName("findBetweenPrice should works")
    void findBetweenPrice() {
        when(albumRepositoryMock.findByPriceBetween(anyDouble(), anyDouble()))
            .thenReturn(Set.of(DataDummy.ALBUM));

        var result = albumService.findBetweenPrice(10.0, 100.0);

        assertFalse(result.isEmpty());
        assertEquals(1, result.size());
        
        verify(albumRepositoryMock, times(1))
            .findByPriceBetween(10.0, 100.0);

        when(albumRepositoryMock.findByPriceBetween(anyDouble(), anyDouble()))
            .thenReturn(Collections.emptySet());

        assertThrows(NoSuchElementException.class, 
            () -> albumService.findBetweenPrice(0.0, 1.0));  
        
        verify(albumRepositoryMock, times(1))
            .findByPriceBetween(0.0, 1.0);
    }

    @Test
    @DisplayName("addTrack should works")
    void addTrack() {
        assertThrows(NoSuchElementException.class, 
            () -> albumService.addTrack(DataDummy.TRACK_1_DTO, INVALID_ID));

        verify(albumRepositoryMock, times(1))
            .findById(eq(INVALID_ID));

        var result = albumService.addTrack(DataDummy.TRACK_1_DTO, VALID_ID);
        assertEquals(DataDummy.ALBUM_DTO, result);
        verify(albumRepositoryMock, times(2))
            .findById(eq(VALID_ID));
        verify(albumRepositoryMock, times(1))
            .save(any(AlbumEntity.class));
    }

    @Test
    @DisplayName("removeTrack should works")
    void removeTrack() {
        when(trackRepositoryMock.existsById(INVALID_ID))
            .thenReturn(false);
            
        assertThrows(NoSuchElementException.class, 
            () -> albumService.removeTrack(DataDummy.TRACK_1_DTO, INVALID_ID));

        verify(albumRepositoryMock, times(1))
            .findById(eq(INVALID_ID));

        when(trackRepositoryMock.existsById(DataDummy.TRACK_1.getTrackId()))
            .thenReturn(true);

        var result = albumService.removeTrack(DataDummy.TRACK_1_DTO, VALID_ID);
        assertEquals(DataDummy.ALBUM_DTO, result);
        verify(albumRepositoryMock, times(1))
            .findById(eq(VALID_ID));
        verify(albumRepositoryMock, times(2))
            .save(any(AlbumEntity.class));
    }

}
